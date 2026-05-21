import 'package:amina_project/utils/shared_pref.dart';
import 'package:amina_project/views/screens/home_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SignupController extends GetxController {
  final Rx<TextEditingController> userconttroller = TextEditingController().obs;
  final Rx<TextEditingController> emailcontroller = TextEditingController().obs;
  final Rx<TextEditingController> passwordcontroller =
      TextEditingController().obs;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final RxBool loadingicon = false.obs;

  void onsigup() async {
    try {
      loadingicon.value = true;
      await _auth.createUserWithEmailAndPassword(
        email: emailcontroller.value.text.trim(),
        password: passwordcontroller.value.text,
      );
      loadingicon.value = false;
      await Userprefrences().onsave(_auth.currentUser!.uid);
      Get.offAll(() => const HomeScreen());
      _toast('Account created!', isError: false);
    } on FirebaseAuthException catch (e) {
      loadingicon.value = false;
      _toast(_messageFor(e.code), isError: true);
    }
  }

  String _messageFor(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'An account already exists with this email';
      case 'invalid-email':
        return 'Email format is invalid';
      case 'weak-password':
        return 'Password is too weak (use 6+ characters)';
      case 'operation-not-allowed':
        return 'Email sign-up is disabled in Firebase Console';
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
