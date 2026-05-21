import 'package:amina_project/views/auth_views/auth_landing.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../utils/shared_pref.dart';
import '../views/screens/add_friends_screen.dart';

class HomeController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  Userprefrences up = Userprefrences();

  void logout() async {
    try {
      await _auth.signOut();
      await up.removeuser();
      Get.offAll(() => const AuthLanding());
      _toast('See you soon!', isError: false);
    } on FirebaseAuthException catch (e) {
      _toast(e.code, isError: true);
    }
  }

  void goToAddFriendScreen() {
    Get.to(() => AddFriendsScreen());
  }

  void _toast(String message, {required bool isError}) {
    final ctx = Get.context;
    if (ctx == null) return;
    ScaffoldMessenger.of(ctx).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade600 : Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }
}
