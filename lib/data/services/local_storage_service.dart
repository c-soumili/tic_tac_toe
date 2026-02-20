import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tic_tac_toe/core/errors/result.dart';
import 'package:tic_tac_toe/core/models/user_model.dart';

class LocalStorageService {
  Future<ResultStatus> saveUser(UserModel user) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();

      final String userJson = jsonEncode(user.toJson());
      await prefs.setString('user', userJson);
      return Success(data: user);
    } catch (e) {
      rethrow;
    }
  }

  Future<UserModel?> retrieveUser() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();

      final userJson = prefs.getString('user');
      if (userJson == null) {
        return null;
      }

      final Map<String, dynamic> userData = jsonDecode(userJson);

      return UserModel.fromJson(userData);
    } catch (e) {
      return null;
    }
  }
}
