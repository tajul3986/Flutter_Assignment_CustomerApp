import 'package:customer/model/customer.dart';
import 'package:get/get.dart';
import '../services/api_service.dart';


class CustomerController extends GetxController {
  final customers = <Customer>[].obs;
  final isLoading = false.obs;
  final isMoreLoading = false.obs;
  final page = 1.obs;
  final pageSize = 20;
  final hasMore = true.obs;
  final searchQuery = ''.obs;
  final sortBy = 'Balance'.obs;

  Future<void> fetchFirst({String search = ''}) async {
    page.value = 1;
    hasMore.value = true;
    customers.clear();
    searchQuery.value = search;
    await fetchPage();
  }

  Future<void> fetchPage() async {
    if (!hasMore.value) return;
    if (page.value == 1) {
      isLoading.value = true;
    } else {
      isMoreLoading.value = true;
    }

    try {
      final path = 'GetCustomerList';
      final query = {
        'searchquery': searchQuery.value,
        'pageNo': page.value.toString(),
        'pageSize': pageSize.toString(),
        'SortyBy': sortBy.value,
      };

      final resp = await ApiService.get(path, query: query);
      final data = resp.data;

      // Expecting array or map with "data" key
      List items = [];
      if (data is List) {
        items = data;
      } else if (data is Map) {
        // common shapes: { "Data": [...], "Total": 200}
        if (data.containsKey('Data')) {
          final d = data['Data'];
          if (d is List) items = d;
        } else if (data.containsKey('data')) {
          final d = data['data'];
          if (d is List) items = d;
        } else {
          // try to find a list inside
          items = data.values.firstWhere((v) => v is List, orElse: () => []) as List;
        }
      }

      if (items.isEmpty && page.value == 1) {
        // No data
        hasMore.value = false;
      } else {
        final parsed = items.map((e) {
          if (e is Map<String, dynamic>) {
            return Customer.fromJson(e);
          } else if (e is Map) {
            return Customer.fromJson(Map<String, dynamic>.from(e));
          } else {
            return null;
          }
        }).whereType<Customer>().toList();

        customers.addAll(parsed);
        if (parsed.length < pageSize) {
          hasMore.value = false;
        } else {
          page.value += 1;
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to load customers: $e', snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
      isMoreLoading.value = false;
    }
  }

  @override
  void refresh() => fetchFirst();
}
