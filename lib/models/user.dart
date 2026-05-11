import '../enums/gender.dart';

class UserModel {
  final String firstName;
  final String lastName;
  final String email;
  final String password;
  final Gender gender;

  UserModel({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.password,
    required this.gender,
  });

  String get fullName => '$firstName $lastName';

  Map<String, dynamic> toMap() => {
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'password': password,
        'gender': gender.name,
      };

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
        firstName: map['firstName'] as String,
        lastName: map['lastName'] as String,
        email: map['email'] as String,
        password: map['password'] as String,
        gender: Gender.values.firstWhere((g) => g.name == map['gender']),
      );
}
