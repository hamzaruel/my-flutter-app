import 'package:amina_project/views/screens/home_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../utils/shared_pref.dart';

class LoginControllery extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final Rx<TextEditingController> emailcontroller = TextEditingController().obs;
  final Rx<TextEditingController> passwordcontroller =
      TextEditingController().obs;
  final RxBool loadingicon = false.obs;

  void onlogin() async {
    try {
      loadingicon.value = true;
      await _auth.signInWithEmailAndPassword(
        email: emailcontroller.value.text.trim(),
        password: passwordcontroller.value.text,
      );
      loadingicon.value = false;
      await Userprefrences().onsave(_auth.currentUser!.uid);
      Get.offAll(() => const HomeScreen());
      _toast('Welcome back!', isError: false);
    } on FirebaseAuthException catch (e) {
      loadingicon.value = false;
      _toast(_messageFor(e.code), isError: true);
    }
  }

  String _messageFor(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Email format is invalid';
      case 'user-not-found':
      case 'invalid-credential':
        return 'No account found with these details';
      case 'wrong-password':
        return 'Wrong password';
      case 'user-disabled':
        return 'This account is disabled';
      case 'too-many-requests':
        return 'Too many attempts, try again later';
      case 'operation-not-allowed':
        return 'Email sign-in is disabled in Firebase Console';
      default:
        return code;
    }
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
