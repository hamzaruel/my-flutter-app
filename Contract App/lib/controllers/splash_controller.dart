import 'package:amina_project/utils/shared_pref.dart';
import 'package:amina_project/views/auth_views/auth_landing.dart';
import 'package:amina_project/views/screens/home_screen.dart';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

class SplashController extends GetxController {
  Userprefrences up = Userprefrences();

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(seconds: 2), () async {
        final value = await up.getuers();
        if (value == null) {
          Get.offAll(() => const AuthLanding());
        } else {
          Get.offAll(() => const HomeScreen());
        }
      });
    });
  }
}
