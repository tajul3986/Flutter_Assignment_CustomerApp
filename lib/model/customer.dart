class Customer {
  final String id;
  final String name;
  final String phone;
  final String imagePath; // relative path from imageBaseLink
  final double balance;
  final String address;

  Customer({
    required this.id,
    required this.name,
    required this.phone,
    required this.imagePath,
    required this.balance,
    required this.address,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: (json['CustomerId'] ?? json['Id'] ?? json['id'] ?? '').toString(),

      name: (json['CustomerName'] ?? json['Name'] ?? json['name'] ?? '')
          .toString(),

      phone: (json['Phone'] ??
              json['phone'] ??
              json['Mobile'] ??
              json['ContactNo'] ??
              '')
          .toString(),

      imagePath: (json['ImagePath'] ??
              json['Image'] ??
              json['image'] ??
              json['Picture'] ??
              '')
          .toString(),

      balance: double.tryParse(
              (json['Balance'] ?? json['balance'] ?? json['TotalDue'] ?? '0')
                  .toString()) ??
          0.0,

      // Address fixed here
      address: (json['PrimaryAddress'] ??
              json['Address'] ??
              json['SecoundaryAddress'] ??
              json['SecondaryAddress'] ??
              '')
          .toString(),
    );
  }
}
