import 'package:get_storage/get_storage.dart';
import '../constants/app_constants.dart';

class StorageService {
  static final GetStorage _storage = GetStorage();

  static Future<void> init() async {
    await GetStorage.init();
  }

  // Onboarding
  static bool get isOnboardingCompleted {
    return _storage.read(AppConstants.storageOnboardingCompleted) ?? false;
  }

  static Future<void> setOnboardingCompleted(bool value) async {
    await _storage.write(AppConstants.storageOnboardingCompleted, value);
  }

  // Authentication
  static String? get userToken {
    return _storage.read(AppConstants.storageUserToken);
  }

  static Future<void> setUserToken(String? token) async {
    if (token == null) {
      await _storage.remove(AppConstants.storageUserToken);
    } else {
      await _storage.write(AppConstants.storageUserToken, token);
    }
  }

  static String? get userId {
    return _storage.read(AppConstants.storageUserId);
  }

  static Future<void> setUserId(String? id) async {
    if (id == null) {
      await _storage.remove(AppConstants.storageUserId);
    } else {
      await _storage.write(AppConstants.storageUserId, id);
    }
  }

  // User Data
  static Map<String, dynamic>? get userData {
    return _storage.read(AppConstants.storageUserData);
  }

  static Future<void> setUserData(Map<String, dynamic>? data) async {
    if (data == null) {
      await _storage.remove(AppConstants.storageUserData);
    } else {
      await _storage.write(AppConstants.storageUserData, data);
    }
  }

  // Language
  static String get language {
    return _storage.read(AppConstants.storageLanguage) ?? 'en';
  }

  static Future<void> setLanguage(String lang) async {
    await _storage.write(AppConstants.storageLanguage, lang);
  }

  // Generic methods
  static T? read<T>(String key) {
    return _storage.read<T>(key);
  }

  static Future<void> write(String key, dynamic value) async {
    await _storage.write(key, value);
  }

  static Future<void> remove(String key) async {
    await _storage.remove(key);
  }

  static Future<void> clear() async {
    await _storage.erase();
  }
}











