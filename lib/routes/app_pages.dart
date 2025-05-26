import 'package:epi/routes/bindings/login_binding.dart';
import 'package:epi/routes/bindings/registration_binding.dart';
import 'package:epi/screens/SplashScreen.dart';
import 'package:epi/screens/auth/createNewPasswordScreen.dart';
import 'package:epi/screens/auth/forgotScreen.dart';
import 'package:epi/screens/auth/loginScreen.dart';
import 'package:epi/screens/auth/registrationScreen.dart';
import 'package:epi/screens/auth/verifyEmailScreen.dart';
import 'package:epi/screens/achievements/achievement_screen.dart';
import 'package:epi/screens/character_screens/mithu_character.dart';
import 'package:epi/screens/character_screens/welcome_character.dart';
import 'package:epi/screens/chatbot_screen.dart';
import 'package:epi/screens/settings/setting_screen.dart';
import 'package:get/get.dart';
import '../screens/OnboardingScreen.dart';
import '../screens/modules/module_screen.dart';
import '../widgets/custom_navbar.dart';
import 'app_routes.dart';
import 'bindings/navbar_binding.dart';

class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.SPLASH,
      page: () => SplashScreen(),
    ),
    GetPage(
      name: AppRoutes.ONBOARDING,
      page: () => OnboardingScreen(),
    ),
    GetPage(
      name: AppRoutes.LOGIN,
      page: () => LoginScreen(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: AppRoutes.REGISTER,
      page: () => RegistrationScreen(),
      binding: RegistrationBinding(),
    ),
    GetPage(name: AppRoutes.MITHUCHARACTER, page: () => MithuCharacter()),
    GetPage(name: AppRoutes.WELCOMECHARACTER, page: () => WelcomeCharacter()),

    GetPage(
      name: AppRoutes.FORGOTPASSWORD,
      page: () => ForgotScreen(),
    ),
    GetPage(
      name: AppRoutes.VERIFYEMAIL,
      page: () => VerifyEmailScreen(),
    ),
    GetPage(
      name: AppRoutes.NEWPASSWORD,
      page: () => CreateNewPasswordScreen(),
    ),
    GetPage(
      name: AppRoutes.NAVBAR,
      page: () => CustomNavbar(),
      binding: NavbarBinding(),
    ),

    GetPage(
      name: AppRoutes.MODULE,
      page: () => ModuleScreen(),
    ),

    GetPage(
      name: AppRoutes.SETTINGS,
      page: () => SettingScreen(),
      // binding: RegistrationBinding(),
    ),
    GetPage(
      name: AppRoutes.ACHIEVEMENTS,
      page: () => AchievementsScreen(),
      // binding: RegistrationBinding(),
    ),
    GetPage(
      name: AppRoutes.CHATBOT,
      page: () => ChatbotScreen(),
      // binding: RegistrationBinding(),
    ),
  ];
}
