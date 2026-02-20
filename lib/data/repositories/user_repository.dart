import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/rendering.dart';
import 'package:tic_tac_toe/core/models/user_stats.dart';
import 'package:tic_tac_toe/core/models/user_model.dart';

abstract class UserRepository {
  Future<void> createUser({
    required UserModel user,
    required UserStats userStats,
  });
  Future<UserStats?> fetchUserStats({required UserModel user});
  Future<void> updateUserStats({
    required UserModel user,
    required UserStats stats,
  });
}

class UserFirestoreRepository implements UserRepository {
  final FirebaseFirestore db = FirebaseFirestore.instance;

  @override
  Future<void> createUser({
    required UserModel user,
    required UserStats userStats,
  }) async {
    try {
      await db
          .collection("users")
          .doc(user.uId)
          .collection(user.userName)
          .doc("stats")
          .set(userStats.toJson());
      debugPrint("===>>>> set data !");
    } on FirebaseException catch (_) {
      rethrow;
    } on Exception catch (_) {
      rethrow;
    }
  }

  @override
  Future<UserStats?> fetchUserStats({required UserModel user}) async {
    try {
      DocumentSnapshot<Map<String, dynamic>> data = await db
          .collection("users")
          .doc(user.uId)
          .collection(user.userName)
          .doc("stats")
          .get();
      Map<String, dynamic>? statData = data.data();

      if (statData == null) {
        return null;
      }

      final jsonData = jsonDecode(jsonEncode(statData));

      UserStats stats = UserStats.fromJson(jsonData);

      return stats;
    } on FirebaseException catch (_) {
      rethrow;
    } on Exception catch (_) {
      rethrow;
    }
  }

  @override
  Future<void> updateUserStats({
    required UserModel user,
    required UserStats stats,
  }) async {
    try {
      await db
          .collection("users")
          .doc(user.uId)
          .collection(user.userName)
          .doc("stats")
          .set(stats.toJson());

      debugPrint("===>>>> updated stats !");
    } on FirebaseException catch (_) {
      rethrow;
    } on Exception catch (_) {
      rethrow;
    }
  }
}
