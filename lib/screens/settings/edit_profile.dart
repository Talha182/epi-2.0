// ignore_for_file: library_private_types_in_public_api

import 'package:epi/widgets/customAppBar.dart';
import 'package:epi/widgets/myCustomButton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:epi/floor/database_service.dart';
import 'package:epi/floor/Entities/user_entity.dart';
import 'package:epi/widgets/custom_label_textfield.dart';
import '../../utils/ColorsSys.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  _EditProfileScreenState createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final box = GetStorage();
  late DatabaseService _databaseService;
  User? _user;
  bool _isLoading = true;
  String? selectedAvatar;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _databaseService = DatabaseService();
    _fetchUserDetails();
  }

  Future<void> _fetchUserDetails() async {
    final userId = box.read('userId');
    if (userId != null) {
      final userDao = _databaseService.userDao;
      final user = await userDao.findUserById(userId);
      if (mounted) {
        setState(() {
          _user = user;
          nameController.text = user?.name ?? '';
          // emailController.text = user?.email ?? '';
          passwordController.text = '*******';
          selectedAvatar = user?.imagePath ?? "assets/default_avatar.png";
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _updateProfile() async {
    if (_user == null) return;

    final updatedUser = User(
      id: _user!.id,
      name: nameController.text.trim(),
      // email: emailController.text.trim(),
      password: passwordController.text.trim() == '*******'
          ? _user!.password
          : passwordController.text.trim(),
      imagePath: selectedAvatar!,
      age: _user!.age,
      gender: _user!.gender,
      phone: _user!.phone,
      cnic: _user!.cnic,
      province: _user!.province,
      district: _user!.district,
      tehsil: _user!.tehsil,
      unionCouncil: _user!.unionCouncil,
      epiCenter: _user!.epiCenter,
      education: _user!.education,
      serviceYears: _user!.serviceYears,
    );

    final userDao = _databaseService.userDao;
    await userDao.updateUser(updatedUser);

    box.write('userName', updatedUser.name);
    // box.write('userEmail', updatedUser.email);
    box.write('userImage', selectedAvatar);

    _showSnackbar(
      title: "Success",
      message: "Profile Updated Successfully!",
      backgroundColor: Color(0xff4AFE5F),
    );
  }

  void _showSnackbar(
      {required String title,
      required String message,
      required Color backgroundColor}) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: backgroundColor,
      colorText: Colors.white,
      duration: Duration(seconds: 2),
      margin: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      borderRadius: 8,
      snackStyle: SnackStyle.FLOATING,
      messageText: Text(
        message,
        style: Get.textTheme.bodySmall?.copyWith(
          fontSize: 12, // Smaller font size
          fontWeight: FontWeight.w400,
          color: Colors.white,
        ),
      ),
      titleText: Text(
        title,
        style: Get.textTheme.bodySmall?.copyWith(
          fontSize: 13, // Slightly larger title
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  void _showAvatarSelectionDialog() {
    List<String> avatarPaths = [
      "assets/images/men.png",
      "assets/images/women.png",
      "assets/images/girl.png",
      "assets/images/boy.png",
    ];

    Get.dialog(
      StatefulBuilder(
        builder: (context, setStateDialog) {
          return Dialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("Choose your avatar",
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: ColorSys.primary,
                          )),
                  SizedBox(height: 16),
                  GridView.builder(
                    shrinkWrap: true,
                    itemCount: avatarPaths.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemBuilder: (context, index) {
                      bool isSelected = selectedAvatar == avatarPaths[index];
                      return GestureDetector(
                        onTap: () {
                          setStateDialog(() {
                            selectedAvatar = avatarPaths[index];
                          });
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? ColorSys.primary
                                  : Colors.transparent,
                              width: 3,
                            ),
                          ),
                          child: CircleAvatar(
                            radius: 40,
                            backgroundImage: AssetImage(avatarPaths[index]),
                          ),
                        ),
                      );
                    },
                  ),
                  SizedBox(height: 16),
                  MyCustomButton(
                      title: "Confirm",
                      onPressed: () {
                        setState(() {});
                        Get.back();
                      })
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        showBackButton: true,
        title: "Account",
        showThreeDots: true,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: EdgeInsets.all(20.0),
              child: SingleChildScrollView(
                child: AnimationLimiter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: AnimationConfiguration.toStaggeredList(
                      duration: const Duration(milliseconds: 375),
                      childAnimationBuilder: (widget) => SlideAnimation(
                        verticalOffset: 50.0,
                        child: FadeInAnimation(
                          child: widget,
                        ),
                      ),
                      children: [
                        SizedBox(height: 20),
                        Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            CircleAvatar(
                              radius: 80,
                              backgroundImage: AssetImage(selectedAvatar!),
                            ),
                            Positioned(
                              right: 20,
                              child: GestureDetector(
                                onTap: _showAvatarSelectionDialog,
                                child: Container(
                                  padding: EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: SvgPicture.asset(
                                      'assets/images/edit.svg'),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 20),
                        CustomTextField(
                          hintText: "",
                          label: "Name",
                          controller: nameController,
                          isPassword: false,
                        ),

                        CustomTextField(
                          hintText: "",
                          label: "Password",
                          controller: passwordController,
                          isPassword: true,
                        ),
                        SizedBox(height: 20),
                        MyCustomButton(
                          title: "Save Changes",
                          onPressed: _updateProfile,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
