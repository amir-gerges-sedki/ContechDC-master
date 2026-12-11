import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login(String username, String password);
  Future<void> logout();
  Future<UserModel> checkSession();
  UserModel? getCachedUser();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient apiClient;
  final SharedPreferences prefs;

  AuthRemoteDataSourceImpl({
    required this.apiClient,
    required this.prefs,
  });

  @override
  Future<UserModel> login(String username, String password) async {
    final response = await apiClient.post(
      ApiConstants.login,
      data: {
        'username': username,
        'password': password,
      },
    );

    if (response.statusCode == 200 && response.data != null) {
      final token = response.data['token']?.toString();
      if (token != null && token.isNotEmpty) {
        await prefs.setString(ApiConstants.sessionKey, token);
      } else {
        final rawCookies = response.headers['set-cookie'];
        if (rawCookies != null && rawCookies.isNotEmpty) {
          for (final cookie in rawCookies) {
            final match = RegExp(r'contech_session=([^;]+)').firstMatch(cookie);
            if (match != null) {
              final cookieToken = match.group(1);
              if (cookieToken != null) {
                await prefs.setString(ApiConstants.sessionKey, cookieToken);
              }
            }
          }
        }
      }

      final userData = response.data['user'];
      if (userData is Map<String, dynamic>) {
        final user = UserModel.fromJson(userData);
        await prefs.setString(ApiConstants.userKey, jsonEncode(user.toJson()));
        return user;
      }
    }
    throw const ServerException(message: 'Invalid response from server');
  }

  @override
  Future<void> logout() async {
    try {
      await apiClient.post(ApiConstants.logout);
    } catch (_) {
      // Ignore network errors on logout
    } finally {
      await prefs.remove(ApiConstants.sessionKey);
      await prefs.remove(ApiConstants.userKey);
    }
  }

  @override
  Future<UserModel> checkSession() async {
    final response = await apiClient.get(ApiConstants.session);

    if (response.statusCode == 200 && response.data != null) {
      final userData = response.data['user'];
      if (userData is Map<String, dynamic>) {
        final user = UserModel.fromJson(userData);
        await prefs.setString(ApiConstants.userKey, jsonEncode(user.toJson()));
        return user;
      }
    }
    throw const UnauthorizedException();
  }

  @override
  UserModel? getCachedUser() {
    final cachedStr = prefs.getString(ApiConstants.userKey);
    if (cachedStr != null && cachedStr.isNotEmpty) {
      try {
        final json = jsonDecode(cachedStr) as Map<String, dynamic>;
        return UserModel.fromJson(json);
      } catch (_) {
        return null;
      }
    }
    return null;
  }
}
