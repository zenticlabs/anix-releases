import 'dart:async';
import 'package:anix/core/config/app_language.dart';
import 'package:anix/data/repositories/auth_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/user_profile.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeAuthRepository extends AuthRepository {
  FakeAuthRepository()
    : super(
        graphqlService: AniListGraphqlService(),
        storageService: AuthStorageService(),
      );

  String? lastSignedToken;
  bool isGuestMode = false;
  AppLanguage language = AppLanguage.system;

  @override
  Future<AppLanguage> loadLanguage() async => language;

  @override
  Future<void> saveLanguage(AppLanguage value) async => language = value;

  @override
  Future<AuthSession> loadSession() async => AuthSession(
    username: lastSignedToken != null ? 'TestUser' : '',
    userId: lastSignedToken != null ? 1 : null,
    accessToken: lastSignedToken,
    isGuest: isGuestMode,
  );

  @override
  Future<UserProfile> signInWithToken(String token) async {
    lastSignedToken = token;
    isGuestMode = false;
    return const UserProfile(id: 1, name: 'TestUser');
  }

  @override
  Future<void> enterAsGuest() async {
    lastSignedToken = null;
    isGuestMode = true;
  }

  @override
  Future<bool> takeNews(AuthSession session) async => false;
}

class ThrowingSecureStorage extends FlutterSecureStorage {
  const ThrowingSecureStorage();

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) {
    throw Exception('keystore write error');
  }
}

class CountingAuthRepository extends AuthRepository {
  CountingAuthRepository({
    required super.graphqlService,
    required super.storageService,
  });

  int signInCalls = 0;
  bool authenticated = true;

  @override
  Future<UserProfile> signInWithToken(String token) async {
    signInCalls++;
    authenticated = true;
    return const UserProfile(id: 7, name: 'Neko');
  }

  @override
  Future<AuthSession> loadSession() async => AuthSession(
    username: authenticated ? 'User' : '',
    accessToken: authenticated ? 'tok' : null,
    hasCompletedAppearanceSetup: true,
  );

  @override
  Future<bool> takeNews(AuthSession session) async => false;

  @override
  Future<void> enterAsGuest() async {
    authenticated = false;
  }

  @override
  Future<void> signOut() async {
    authenticated = false;
  }
}

/// In-memory secure storage holding a single value (the access token).
class MemorySecureStorage extends FlutterSecureStorage {
  MemorySecureStorage([this._token]);

  String? _token;

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => _token;

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    _token = value;
  }

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    _token = null;
  }
}

class SignedInAuthRepository extends AuthRepository {
  SignedInAuthRepository()
    : super(
        graphqlService: AniListGraphqlService(),
        storageService: AuthStorageService(),
      );

  @override
  Future<AuthSession> loadSession() async => const AuthSession(
    username: 'animefan',
    userId: 7,
    accessToken: 'tok_test',
  );

  @override
  Future<bool> takeNews(AuthSession session) async => false;
}
