// ignore_for_file: file_names, library_private_types_in_public_api

import 'package:epi/controllers/registrationController.dart';
import 'package:epi/utils/ColorsSys.dart';
import 'package:epi/widgets/custom_label_textfield.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart'; // Import the package
import '../../widgets/custom_dropdown_field.dart';
import '../privacy_policy/privacy_policy.dart';
import '../privacy_policy/terms_condition.dart';

class RegistrationScreen extends StatelessWidget {
  RegistrationScreen({super.key});
  final RegistrationController controller = Get.put(RegistrationController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        actions: [SizedBox(width: 50)],
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: ColorSys.primary,
            size: 18,
          ),
          onPressed: () {
            controller.currentPage.value > 0
                ? controller.pageController.previousPage(
              duration: Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            )
                : Get.back();
          },
        ),
        title: Obx(() => Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            3,
                (index) => AnimatedContainer(
              duration: Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              margin: EdgeInsets.symmetric(horizontal: 4.0),
              width: 40.0,
              height: 6.0,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: controller.currentPage.value >= index
                    ? ColorSys.primary
                    : ColorSys.gray,
              ),
            ),
          ),
        )),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Form(
          key: controller.formKey,
          child: SingleChildScrollView( // Wrap content in SingleChildScrollView
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              bottom: 20
                // bottom: MediaQuery.of(context).viewInsets.bottom + 16, // Dynamic padding for keyboard
            ),
            child: Column(
              children: [
                Obx(() => _buildTitleAndDescription(context)),
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.65, // Limit height of PageView
                  child: PageView(
                    physics: NeverScrollableScrollPhysics(),
                    controller: controller.pageController,
                    onPageChanged: (index) {
                      controller.onPageChanged(index);
                    },
                    children: [
                      _buildPersonalInfoForm(),
                      _buildContactInfoForm(),
                      _buildAdditionalInfoForm(),
                    ],
                  ),
                ),
                Obx(() => SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: controller.isNextButtonEnabled.value
                        ? () {
                      controller.nextOrSubmit();
                    }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorSys.primary,
                      padding: EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      controller.currentPage.value < 2 ? 'Next' : 'Submit',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: Colors.white),
                    ),
                  ),
                )),
              ],
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildTitleAndDescription(BuildContext context) {
    List<String> titles = ["Personal", "Security", "Details"];
    List<String> descriptions = [
      "Help us get to know you better! Share a few details and select your avatar.",
      "Your privacy matters to us. Secure your account by filling this section.",
      "Provide your basic demographic data and relevant experience."
    ];
    List<String> gifs = [
      "assets/images/blinking.gif",
      "assets/images/eye-cover.gif",
      "assets/images/eye-uncover.gif"
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: 4,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(titles[controller.currentPage.value],
                  softWrap: true,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: ColorSys.colorBlue1000,
                      fontWeight: FontWeight.bold)),
              SizedBox(height: 6),
              Text(
                descriptions[controller.currentPage.value],
                style: Theme.of(context)
                    .textTheme
                    .labelSmall
                    ?.copyWith(color: ColorSys.textGrey),
                softWrap: true,
              ),
            ],
          ),
        ),
        Expanded(
          flex: 2,
          child: GifWidget(gifPath: gifs[controller.currentPage.value]),
        ),
      ],
    );
  }

  Widget _buildPersonalInfoForm() {
    return AnimationLimiter(
      child: SingleChildScrollView(
        child: Column(
          children: AnimationConfiguration.toStaggeredList(
            duration: const Duration(milliseconds: 375),
            childAnimationBuilder: (widget) => SlideAnimation(
              verticalOffset: 50.0,
              child: FadeInAnimation(
                child: widget,
              ),
            ),
            children: [
              CustomTextField(
                  controller: controller.nameController,
                  hintText: 'Name',
                  label: 'Name',
                  onChanged: (_) => controller.validateForm()),
              CustomTextField(
                  controller: controller.ageController,
                  hintText: 'Age',
                  label: 'Age',
                  textInputType: TextInputType.number,
                  onChanged: (_) => controller.validateForm()),
              CustomDropdownField(
                hintText: "Gender",
                controller: controller.genderController,
                items: ['Male', 'Female', 'Other'],
                label: 'Gender',
                onChanged: (value) {
                  controller.genderController.text = value;
                  controller.validateForm();
                },
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Text("Choose your avatar",
                    style: Theme.of(Get.context!).textTheme.bodyLarge?.copyWith(
                        color: ColorSys.primary, fontWeight: FontWeight.bold)),
              ),
              _buildImageSelector(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactInfoForm() {
    return AnimationLimiter(
      child: SingleChildScrollView(
        child: Column(
          children: AnimationConfiguration.toStaggeredList(
            duration: const Duration(milliseconds: 375),
            childAnimationBuilder: (widget) => SlideAnimation(
              verticalOffset: 50.0,
              child: FadeInAnimation(
                child: widget,
              ),
            ),
            children: [

              CustomTextField(
                  controller: controller.phoneController,
                  hintText: 'Phone Number',
                  label: 'Phone Number',
                  onChanged: (_) => controller.validateForm(),
                textInputType: TextInputType.number,
              ),
              CustomTextField(
                  controller: controller.cnicController,
                  hintText: 'CNIC Number',
                  label: 'CNIC Number',
                  onChanged: (_) => controller.validateForm(),

                textInputType: TextInputType.number,
              ),
              CustomTextField(
                  controller: controller.passwordController,
                  hintText: 'Password',
                  label: 'Password',
                  isPassword: true,
                  onChanged: (_) => controller.validateForm()),
              CustomTextField(
                  controller: controller.confirmPasswordController,
                  hintText: 'Confirm Password',
                  label: 'Confirm Password',
                  isPassword: true,
                  onChanged: (_) => controller.validateForm()),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Obx(() => Checkbox(
                        focusColor: ColorSys.gray,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                        side: BorderSide(
                          color: ColorSys.gray,
                          width: 1.0,
                        ),
                        value: controller.isPolicyAccepted.value,
                        onChanged: (value) {
                          controller.isPolicyAccepted.value = value ?? false;
                          controller.validateForm();
                        },
                        activeColor: ColorSys.primary,
                      )),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 12.0),
                      child: RichText(
                        text: TextSpan(
                          text: 'I\'ve read and agree with the ',
                          style: Theme.of(Get.context!)
                              .textTheme
                              .labelSmall
                              ?.copyWith(color: ColorSys.textGrey),
                          children: [
                            TextSpan(
                              text: 'Terms and Conditions',
                              style: Theme.of(Get.context!)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                      color: ColorSys.primary,
                                      fontWeight: FontWeight.bold),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () {
                                  _showPolicyDialog(Get.context!,
                                      isPrivacyPolicy: false);
                                },
                            ),
                            TextSpan(
                              text: ' and the ',
                              style: Theme.of(Get.context!)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(color: ColorSys.textGrey),
                            ),
                            TextSpan(
                              text: 'Privacy Policy.',
                              style: Theme.of(Get.context!)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                      color: ColorSys.primary,
                                      fontWeight: FontWeight.bold),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () {
                                  _showPolicyDialog(Get.context!,
                                      isPrivacyPolicy: true);
                                },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPolicyDialog(BuildContext context,
      {required bool isPrivacyPolicy}) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.white, // Explicitly set background color
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          child: Container(
            width: double.maxFinite,
            constraints: BoxConstraints(maxHeight: 550),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.0),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16.0, 40.0, 16.0, 8.0),
                      child: Text(
                        isPrivacyPolicy
                            ? "Privacy Policy"
                            : "Terms and Conditions",
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: ColorSys.primary,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ),
                    Expanded(
                      child: isPrivacyPolicy
                          ? PrivacyPolicyScreen(
                              showAppBar: false,
                              addPadding: false,
                            )
                          : TermsConditionScreen(
                              showAppBar: false,
                              addPadding: false,
                            ),
                    ),
                    SizedBox(height: 20),
                  ],
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: IconButton(
                    icon: Icon(Icons.close, color: ColorSys.primary),
                    onPressed: () => Navigator.of(context).pop(),
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAdditionalInfoForm() {
    return AnimationLimiter(
      child: SingleChildScrollView(
        child: Column(
          children: AnimationConfiguration.toStaggeredList(
            duration: const Duration(milliseconds: 375),
            childAnimationBuilder: (widget) => SlideAnimation(
              verticalOffset: 50.0,
              child: FadeInAnimation(
                child: widget,
              ),
            ),
            children: [
              CustomDropdownField(
                hintText: "Province",
                controller: controller.provinceController,
                items: controller.provinces,
                label: 'Province',
                onChanged: (value) {
                  controller.onProvinceChanged(value);
                },
              ),
              Obx(() {
                final districtItems = controller.districts.toList();
                return CustomDropdownField(
                  hintText: "District",
                  controller: controller.districtController,
                  items: districtItems,
                  label: 'District',
                  onChanged: (value) {
                    controller.onDistrictChanged(value);
                  },
                );
              }),
              Obx(() {
                final tehsilItems = controller.tehsils.toList();
                return CustomDropdownField(
                  hintText: "Tehsil",
                  controller: controller.tehsilController,
                  items: tehsilItems,
                  label: 'Tehsil',
                  onChanged: (value) {
                    controller.onTehsilChanged(value);
                  },
                );
              }),
              Obx(() {
                final unionCouncilItems = controller.unionCouncils.toList();
                return CustomDropdownField(
                  hintText: "Union Council",
                  controller: controller.unionCouncilController,
                  items: unionCouncilItems,
                  label: 'Union Council',
                  onChanged: (value) {
                    controller.onUnionCouncilChanged(value);
                  },
                );
              }),
              CustomTextField(
                controller: controller.epiCenterController,
                hintText: 'EPI Center',
                label: 'EPI Center',
                onChanged: (_) => controller.validateForm(),
              ),
              CustomDropdownField(
                controller: controller.educationController,
                hintText: 'Education',
                items: [
                  'Primary School - Grades 1 to 5',
                  'Middle School - Grades 6 to 8',
                  'Secondary School Certificate/Matric - Grades 9 to 10',
                  'Higher Secondary School Certificate - Grades 11 to 12',
                  'Bachelor\'s Degree or Higher',
                ],
                label: 'Education',
                onChanged: (_) => controller.validateForm(),
              ),
              CustomTextField(
                controller: controller.serviceYearsController,
                hintText: 'Service years',
                label: 'Years of service',
                onChanged: (_) => controller.validateForm(),
                textInputType: TextInputType.number,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageSelector() {
    return AnimationLimiter(
      child: GridView.builder(
        padding: EdgeInsets.symmetric(horizontal: 25),
        physics: NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: controller.imagePaths.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 1.2,
        ),
        itemBuilder: (context, index) {
          return AnimationConfiguration.staggeredGrid(
            position: index,
            duration: const Duration(milliseconds: 375),
            columnCount: 2,
            child: ScaleAnimation(
              child: FadeInAnimation(
                child: GestureDetector(
                  onTap: () {
                    controller.selectedImage.value =
                        controller.imagePaths[index];
                    controller.validateForm();
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Obx(() => Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: controller.imagePaths[index] ==
                                        controller.selectedImage.value
                                    ? ColorSys.primary
                                    : Colors.transparent,
                                width: 3,
                              ),
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                controller.imagePaths[index],
                                width: 100,
                                height: 100,
                                fit: BoxFit.cover,
                              ),
                            ),
                          )),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class GifWidget extends StatefulWidget {
  final String gifPath;

  const GifWidget({super.key, required this.gifPath});

  @override
  _GifWidgetState createState() => _GifWidgetState();
}

class _GifWidgetState extends State<GifWidget> {
  late AssetImage image;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  void _loadImage() {
    image = AssetImage(widget.gifPath);
  }

  @override
  void didUpdateWidget(covariant GifWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.gifPath != widget.gifPath) {
      image.evict();
      _loadImage();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Image(
      key: ValueKey(widget.gifPath),
      image: image,
      width: 130,
      height: 130,
      fit: BoxFit.contain,
    );
  }

  @override
  void dispose() {
    image.evict();
    super.dispose();
  }
}
