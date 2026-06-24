import 'package:flutter_test/flutter_test.dart';
import 'package:dartz/dartz.dart';
import 'package:tuto/core/error/failures.dart' as failures;
import 'package:tuto/features/auth/domain/entities/user_entity.dart';
import 'package:tuto/features/auth/domain/repositories/auth_repository.dart';
import 'package:tuto/features/auth/domain/usecases/login_usecase.dart';
import 'package:tuto/features/auth/domain/usecases/logout_usecase.dart';
import 'package:tuto/features/auth/domain/usecases/register_usecase.dart';
import 'package:tuto/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:tuto/features/auth/presentation/bloc/auth_event.dart';
import 'package:tuto/features/auth/presentation/bloc/auth_state.dart';

class MockAuthRepository implements AuthRepository {
  bool shouldFail = false;
  UserEntity? currentUser;

  @override
  Future<Either<failures.Failure, UserEntity>> login(String email, String password) async {
    if (shouldFail) return Left(failures.AuthFailure('Login failed'));
    return Right(UserEntity(uid: 'test-uid', email: email));
  }

  @override
  Future<Either<failures.Failure, UserEntity>> register(String email, String password) async {
    if (shouldFail) return Left(failures.AuthFailure('Registration failed'));
    return Right(UserEntity(uid: 'test-uid', email: email));
  }

  @override
  Future<Either<failures.Failure, void>> logout() async {
    return const Right(null);
  }

  @override
  Future<Either<failures.Failure, UserEntity?>> getCurrentUser() async {
    if (currentUser != null) return Right(currentUser);
    return const Right(null);
  }

  @override
  Future<Either<failures.Failure, Map<String, dynamic>>> getProfile() async {
    if (shouldFail) return Left(failures.ServerFailure('Profile load failed'));
    return Right({'user': {'uid': 'test-uid', 'email': 'test@test.com'}, 'profile': {'uid': 'test-uid'}});
  }

  @override
  Stream<UserEntity?> authStateChanges() {
    return Stream.value(null);
  }
}

AuthBloc createBloc(MockAuthRepository repo) {
  return AuthBloc(
    loginUseCase: LoginUseCase(repository: repo),
    registerUseCase: RegisterUseCase(repository: repo),
    logoutUseCase: LogoutUseCase(repository: repo),
    authRepository: repo,
  );
}

void main() {
  group('initial state', () {
    test('is AuthInitial', () {
      final repo = MockAuthRepository();
      final bloc = createBloc(repo);
      expect(bloc.state, isA<AuthInitial>());
      bloc.close();
    });
  });

  group('login', () {
    test('emits AuthLoading then AuthAuthenticated on success', () async {
      final repo = MockAuthRepository();
      final bloc = createBloc(repo);
      await Future.delayed(Duration.zero);

      final states = <AuthState>[];
      bloc.stream.listen(states.add);

      bloc.add(const AuthLoginRequested(email: 'test@test.com', password: 'password'));
      await Future.delayed(const Duration(milliseconds: 100));

      expect(states.any((s) => s is AuthLoading), true);
      expect(states.any((s) => s is AuthAuthenticated), true);
      expect(states.whereType<AuthAuthenticated>().last.user.email, 'test@test.com');
      bloc.close();
    });

    test('emits AuthFailure on login failure', () async {
      final repo = MockAuthRepository();
      repo.shouldFail = true;
      final bloc = createBloc(repo);
      await Future.delayed(Duration.zero);

      final states = <AuthState>[];
      bloc.stream.listen(states.add);

      bloc.add(const AuthLoginRequested(email: 'test@test.com', password: 'wrong'));
      await Future.delayed(const Duration(milliseconds: 100));

      expect(states.any((s) => s is AuthFailure), true);
      bloc.close();
    });
  });

  group('register', () {
    test('emits AuthAuthenticated on success', () async {
      final repo = MockAuthRepository();
      final bloc = createBloc(repo);
      await Future.delayed(Duration.zero);

      final states = <AuthState>[];
      bloc.stream.listen(states.add);

      bloc.add(const AuthRegisterRequested(email: 'new@test.com', password: 'password'));
      await Future.delayed(const Duration(milliseconds: 100));

      expect(states.any((s) => s is AuthAuthenticated), true);
      expect(states.whereType<AuthAuthenticated>().last.user.email, 'new@test.com');
      bloc.close();
    });
  });

  group('logout', () {
    test('emits AuthUnauthenticated on success', () async {
      final repo = MockAuthRepository();
      repo.currentUser = const UserEntity(uid: 'test', email: 'test@test.com');
      final bloc = createBloc(repo);
      await Future.delayed(const Duration(milliseconds: 50));

      final states = <AuthState>[];
      bloc.stream.listen(states.add);

      bloc.add(const AuthLogoutRequested());
      await Future.delayed(const Duration(milliseconds: 100));

      expect(states.any((s) => s is AuthUnauthenticated), true);
      bloc.close();
    });
  });

  group('profile', () {
    test('emits AuthProfileLoaded with user info when authenticated', () async {
      final repo = MockAuthRepository();
      repo.currentUser = const UserEntity(uid: 'test-uid', email: 'test@test.com');
      final bloc = createBloc(repo);
      await Future.delayed(const Duration(milliseconds: 50));

      final states = <AuthState>[];
      bloc.stream.listen(states.add);

      bloc.add(const AuthProfileRequested());
      await Future.delayed(const Duration(milliseconds: 100));

      final loaded = states.whereType<AuthProfileLoaded>();
      expect(loaded, isNotEmpty);
      expect(loaded.last.user.email, 'test@test.com');
      expect(loaded.last.profile, containsPair('user', isNotNull));
      bloc.close();
    });

    test('emits AuthProfileError on profile failure', () async {
      final repo = MockAuthRepository();
      repo.currentUser = const UserEntity(uid: 'test-uid', email: 'test@test.com');
      repo.shouldFail = true;
      final bloc = createBloc(repo);
      await Future.delayed(const Duration(milliseconds: 50));

      final states = <AuthState>[];
      bloc.stream.listen(states.add);

      bloc.add(const AuthProfileRequested());
      await Future.delayed(const Duration(milliseconds: 100));

      final error = states.whereType<AuthProfileError>();
      expect(error, isNotEmpty);
      expect(error.last.user.email, 'test@test.com');
      bloc.close();
    });
  });
}
