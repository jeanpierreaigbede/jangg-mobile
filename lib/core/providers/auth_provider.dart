import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/storage_service.dart';

class AuthState {
  final bool isAuthenticated;
  final String? userId;
  final String? userEmail;
  final String? userName;
  final String? userImage;

  AuthState({
    required this.isAuthenticated,
    this.userId,
    this.userEmail,
    this.userName,
    this.userImage,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    String? userId,
    String? userEmail,
    String? userName,
    String? userImage,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      userId: userId ?? this.userId,
      userEmail: userEmail ?? this.userEmail,
      userName: userName ?? this.userName,
      userImage: userImage ?? this.userImage,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(AuthState(isAuthenticated: false)) {
    _checkAuthStatus();
  }

  void _checkAuthStatus() {
    final token = StorageService.userToken;
    final userData = StorageService.userData;

    if (token != null && userData != null) {
      state = AuthState(
        isAuthenticated: true,
        userId: userData['id'] as String?,
        userEmail: userData['email'] as String?,
        userName: userData['name'] as String?,
        userImage: userData['image'] as String?,
      );
    } else {
      state = AuthState(isAuthenticated: false);
    }
  }

  Future<void> login({
    required String userId,
    required String email,
    required String name,
    String? image,
  }) async {
    await StorageService.setUserToken('token_$userId');
    await StorageService.setUserId(userId);
    await StorageService.setUserData({
      'id': userId,
      'email': email,
      'name': name,
      'image': image,
    });

    state = AuthState(
      isAuthenticated: true,
      userId: userId,
      userEmail: email,
      userName: name,
      userImage: image,
    );
  }

  Future<void> logout() async {
    await StorageService.setUserToken(null);
    await StorageService.setUserId(null);
    await StorageService.setUserData(null);

    state = AuthState(isAuthenticated: false);
  }

  void updateUserData({
    String? name,
    String? image,
  }) {
    final currentData = StorageService.userData ?? {};
    final updatedData = {
      ...currentData,
      if (name != null) 'name': name,
      if (image != null) 'image': image,
    };

    StorageService.setUserData(updatedData);

    state = state.copyWith(
      userName: name ?? state.userName,
      userImage: image ?? state.userImage,
    );
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});











