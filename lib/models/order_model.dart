class OrderModel {
  final int id; 
  final int userId; 
  final String productName;
  final String productModel;
  final int quantity;
  final String color;
  final String purchaseLocation;
  final String whereToBuy;
  final double productPrice;
  final String productCurrency;
  final String deliveryCountryCity;
  final String? deliveryStartDate;
  final String? deliveryEndDate;
  final double? totalAmount;
  final String status;
  final DateTime createdAt;
  final String? productImageUrl;

  OrderModel({
    required this.id,
    required this.userId,
    required this.productName,
    required this.productModel,
    required this.quantity,
    required this.color,
    required this.purchaseLocation,
    required this.whereToBuy,
    required this.productPrice,
    required this.productCurrency,
    required this.deliveryCountryCity,
    this.deliveryStartDate,
    this.deliveryEndDate,
    this.totalAmount,
    required this.status,
    required this.createdAt,
    this.productImageUrl,
  });
}