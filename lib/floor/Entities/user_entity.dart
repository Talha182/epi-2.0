import 'package:floor/floor.dart';

@Entity(tableName: 'users')
class User {
  @PrimaryKey(autoGenerate: true)
  final int? id;
  final String name;
  final int age;
  final String gender;
  final String imagePath;
  final String phone;
  final String cnic;
  final String password;
  final String province;
  final String district;
  final String tehsil;
  final String unionCouncil;
  final String epiCenter;
  final String education;
  final int serviceYears;

  User(
      {this.id,
      required this.name,
      required this.age,
      required this.gender,
      required this.imagePath,
      required this.phone,
      required this.cnic,
      required this.password,
      required this.province,
      required this.district,
      required this.tehsil,
      required this.unionCouncil,
      required this.epiCenter,
      required this.serviceYears,
      required this.education});
}
