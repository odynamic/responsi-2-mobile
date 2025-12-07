class Order {
  final int id;
  final String customerName;
  final String phone;
  final String cakeType;
  final String date;
  final String status;

  Order({
    required this.id,
    required this.customerName,
    required this.phone,
    required this.cakeType,
    required this.date,
    required this.status,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      customerName: json['customer_name'],
      phone: json['phone'],
      cakeType: json['cake_type'],
      date: json['date'],
      status: json['status'],
    );
  }
}
