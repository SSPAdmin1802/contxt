import 'dart:io';

import 'package:contxt/controllers/auth/auth_provider.dart';
import 'package:contxt/models/user_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authControllerProvider = Provider((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return AuthController(authRepository: authRepository, ref: ref);
});

final userDataAuthProvider = FutureProvider((ref) {
  final authController = ref.watch(authControllerProvider);
  return authController.getUserData();
});

class AuthController {
  final AuthRepository authRepository;
  final Ref ref;
  AuthController({
    required this.authRepository,
    required this.ref,
  });

  Future<Contxtuser?> getUserData() async {
    Contxtuser? user = await authRepository.getCurrentUserData();
    return user;
  }

  signUpUser(BuildContext context, String emailAddress, String password,
      String userName) async {
    String res = await authRepository.signUpUser(
        context, emailAddress, password, userName);
    return res;
  }

  //  signInUser(BuildContext context, String emailAddress, String password) {
  //   authRepository.signInUser(
  //     context,
  //     emailAddress,
  //     password,
  //   );
  // }

  updateProfile(
    File? profileimage,
    String usrName,
    String bio,
    String phno,
    String uid,
  ) async {
    String res = await authRepository.updateProfile(
        profileimage, usrName, bio, phno, uid, ref);
    return res;
  }

  void exitapp() {
    authRepository.exitapp();
  }
}
