import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/app_preferences.dart';
import '../../../core/services/auth_service.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthService _authService = AuthService();

  AuthBloc() : super(AuthState.initial()) {
    on<AuthCheckStatus>(_onCheckStatus);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<AuthRefreshToken>(_onRefreshToken);
    on<AuthCheckTokenExpiry>(_onCheckTokenExpiry);
  }

  // Add this debug in _onCheckStatus
  Future<void> _onCheckStatus(
      AuthCheckStatus event,
      Emitter<AuthState> emit,
      ) async {
    try {
      final token = await AppPreferences.getAccessToken();
      final loginTime = await AppPreferences.getLoginTime();

      print("========== AUTH CHECK ==========");
      print("Token: ${token.isNotEmpty ? '✅ Present' : '❌ Empty'}");
      print("LoginTime: $loginTime");

      if (token.isNotEmpty) {
        final currentTime = DateTime.now().millisecondsSinceEpoch;
        final elapsedSeconds = (currentTime - loginTime) ~/ 1000;
        final expirySeconds = 900;

        print("Elapsed: $elapsedSeconds seconds");
        print("Expiry: $expirySeconds seconds");

        if (elapsedSeconds >= expirySeconds) {
          print("⏰ Token expired, refreshing...");
          add(AuthRefreshToken());
          return;
        }

        final userId = await AppPreferences.getUserId();
        final orgId = await AppPreferences.getOrgId();
        final userName = await AppPreferences.getUserName();
        final userEmail = await AppPreferences.getUserEmail();

        print("✅ User: $userName ($userId)");
        print("✅ Org: $orgId");

        emit(state.copyWith(
          status: AuthStatus.authenticated,
          userId: userId,
          orgId: orgId,
          userName: userName,
          userEmail: userEmail,
        ));
      } else {
        print("❌ No token found");
        emit(state.copyWith(status: AuthStatus.unauthenticated));
      }
    } catch (e) {
      print("❌ Auth check error: $e");
      emit(state.copyWith(
        status: AuthStatus.unauthenticated,
      ));
    }
  }


  Future<void> _onLoginRequested(
      AuthLoginRequested event,
      Emitter<AuthState> emit,
      ) async {
    emit(state.copyWith(status: AuthStatus.loading));

    try {
      // Validate
      if (event.email.isEmpty || event.password.isEmpty) {
        emit(state.copyWith(
          status: AuthStatus.error,
          errorMessage: 'Please fill all fields',
        ));
        return;
      }

      // Login
      final response = await _authService.login(event.email, event.password);

      if (response.accessToken.isNotEmpty) {
        // Store login time
        await AppPreferences.setLoginTime(DateTime.now().millisecondsSinceEpoch);
        await AppPreferences.setAccessToken(response.accessToken);
        await AppPreferences.setRefreshToken(response.refreshToken);

        final userId = await AppPreferences.getUserId();
        final orgId = await AppPreferences.getOrgId();
        final userName = await AppPreferences.getUserName();
        final userEmail = await AppPreferences.getUserEmail();

        emit(state.copyWith(
          status: AuthStatus.authenticated,
          userId: userId,
          orgId: orgId,
          userName: userName,
          userEmail: userEmail,
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        status: AuthStatus.error,
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }

  Future<void> _onLogoutRequested(
      AuthLogoutRequested event,
      Emitter<AuthState> emit,
      ) async {
    await _authService.logout();
    emit(state.copyWith(
      status: AuthStatus.unauthenticated,
      userId: null,
      orgId: null,
      userName: null,
      userEmail: null,
      errorMessage: null,
    ));
  }

  Future<void> _onRefreshToken(
      AuthRefreshToken event,
      Emitter<AuthState> emit,
      ) async {
    try {
      final response = await _authService.refreshToken();
      if (response.accessToken.isNotEmpty) {
        await AppPreferences.setAccessToken(response.accessToken);
        await AppPreferences.setLoginTime(DateTime.now().millisecondsSinceEpoch);

        final userId = await AppPreferences.getUserId();
        final orgId = await AppPreferences.getOrgId();
        final userName = await AppPreferences.getUserName();
        final userEmail = await AppPreferences.getUserEmail();

        emit(state.copyWith(
          status: AuthStatus.authenticated,
          userId: userId,
          orgId: orgId,
          userName: userName,
          userEmail: userEmail,
        ));
      } else {
        emit(state.copyWith(status: AuthStatus.unauthenticated));
      }
    } catch (e) {
      emit(state.copyWith(
        status: AuthStatus.unauthenticated,
      ));
    }
  }

  Future<void> _onCheckTokenExpiry(
      AuthCheckTokenExpiry event,
      Emitter<AuthState> emit,
      ) async {
    final loginTime = await AppPreferences.getLoginTime();
    final currentTime = DateTime.now().millisecondsSinceEpoch;
    final elapsedSeconds = (currentTime - loginTime) ~/ 1000;
    final expirySeconds = 900; // 15 minutes

    if (elapsedSeconds >= expirySeconds) {
      add(AuthRefreshToken());
    }
  }
}