class TripModel {
  final int id;
  final int userId;
  final String fromLocation;
  final String toLocation;
  final String arrivalDate;
  final String status;
  final DateTime createdAt;

  TripModel({
    required this.id,
    required this.userId,
    required this.fromLocation,
    required this.toLocation,
    required this.arrivalDate,
    required this.status,
    required this.createdAt,
  });
}