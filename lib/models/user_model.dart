class UserModel {
  final int id;
  final String lastName;
  final String firstName;
  final String patronymic;
  final String country;
  final String city;
  final String phone;
  final String email;
  final String password;
  final DateTime createdAt;
  final String? avatarUrl;

  UserModel({
    required this.id,
    required this.lastName,
    required this.firstName,
    required this.patronymic,
    required this.country,
    required this.city,
    required this.phone,
    required this.email,
    required this.password,
    required this.createdAt,
    this.avatarUrl,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'last_name': lastName,
      'first_name': firstName,
      'patronymic': patronymic,
      'country': country,
      'city': city,
      'phone': phone,
      'email': email,
      'password': password,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] is String ? int.parse(json['id']) : json['id'],
      lastName: json['last_name'],
      firstName: json['first_name'],
      patronymic: json['patronymic'] ?? '',
      country: json['country'],
      city: json['city'],
      phone: json['phone'],
      email: json['email'],
      password: json['password'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
