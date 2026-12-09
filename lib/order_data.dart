class Order {
  final String orderId;
  final String customerName;
  final String mobile;
  final String address;
  final String city;
  final String pincode;
  final List<OrderItem> items;
  final int totalPrice;
  final DateTime orderDate;
  final String status;

  Order({
    required this.orderId,
    required this.customerName,
    required this.mobile,
    required this.address,
    required this.city,
    required this.pincode,
    required this.items,
    required this.totalPrice,
    required this.orderDate,
    this.status = "Preparing",
  });
}

class OrderItem {
  final String title;
  final String price;
  final String image;
  final int quantity;

  OrderItem({
    required this.title,
    required this.price,
    required this.image,
    required this.quantity,
  });
}

final List<Order> orders = [];