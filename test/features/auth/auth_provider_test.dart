import 'package:dio/dio.dart';
import 'package:flutter_provider_template/core/network/api_exception.dart';
import 'package:flutter_provider_template/core/storage/token_storage.dart';
import 'package:flutter_provider_template/features/auth/data/auth_repository.dart';
import 'package:flutter_provider_template/features/auth/domain/auth_user.dart';
import 'package:flutter_provider_template/features/auth/presentation/auth_provider.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeTokenStorage extends TokenStorage {
  String? token;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> saveToken(String token) async {
    this.token = token;
  }

  @override
  Future<void> clearToken() async {
    token = null;
  }
}

class _FakeAuthRepository extends AuthRepository {
  _FakeAuthRepository() : super(Dio(), _FakeTokenStorage());

  AuthUser? sessionUser;
  AuthUser? loginResult;
  Exception? loginError;
  Exception? restoreError;
  bool logoutCalled = false;

  @override
  Future<AuthUser?> restoreSession() async {
    if (restoreError != null) throw restoreError!;
    return sessionUser;
  }

  @override
  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    if (loginError != null) throw loginError!;
    return loginResult ??
        AuthUser(id: '1', email: email, name: 'Test User');
  }

  @override
  Future<void> logout() async {
    logoutCalled = true;
    sessionUser = null;
  }
}

void main() {
  late _FakeAuthRepository repository;
  late AuthProvider authProvider;

  setUp(() {
    repository = _FakeAuthRepository();
    authProvider = AuthProvider(repository);
  });

  tearDown(() {
    authProvider.dispose();
  });

  test('restoreSession updates user and clears isInitializing', () async {
    const expectedUser = AuthUser(
      id: 'user_42',
      email: 'alice@example.com',
      name: 'Alice',
    );
    repository.sessionUser = expectedUser;

    expect(authProvider.isInitializing, isTrue);
    expect(authProvider.isAuthenticated, isFalse);

    await authProvider.restoreSession();

    expect(authProvider.isInitializing, isFalse);
    expect(authProvider.isAuthenticated, isTrue);
    expect(authProvider.user, expectedUser);
    expect(authProvider.errorMessage, isNull);
  });

  test('login succeeds, sets user, and returns true', () async {
    const expectedUser = AuthUser(
      id: 'user_1',
      email: 'bob@example.com',
      name: 'Bob',
    );
    repository.loginResult = expectedUser;

    final result = await authProvider.login('bob@example.com', 'secret123');

    expect(result, isTrue);
    expect(authProvider.isSubmitting, isFalse);
    expect(authProvider.isAuthenticated, isTrue);
    expect(authProvider.user, expectedUser);
    expect(authProvider.errorMessage, isNull);
  });

  test('login failure sets errorMessage and returns false', () async {
    repository.loginError = const ApiException(
      message: 'Invalid credentials.',
      statusCode: 401,
    );

    final result = await authProvider.login('bob@example.com', 'wrong');

    expect(result, isFalse);
    expect(authProvider.isSubmitting, isFalse);
    expect(authProvider.isAuthenticated, isFalse);
    expect(authProvider.user, isNull);
    expect(authProvider.errorMessage, 'Invalid credentials.');
  });

  test('logout calls repository and clears user state', () async {
    repository.loginResult = const AuthUser(
      id: 'user_1',
      email: 'bob@example.com',
      name: 'Bob',
    );
    await authProvider.login('bob@example.com', 'secret123');
    expect(authProvider.isAuthenticated, isTrue);

    await authProvider.logout();

    expect(repository.logoutCalled, isTrue);
    expect(authProvider.isAuthenticated, isFalse);
    expect(authProvider.user, isNull);
    expect(authProvider.errorMessage, isNull);
  });
}
