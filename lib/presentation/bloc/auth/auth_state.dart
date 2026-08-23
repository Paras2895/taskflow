enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthState {
  final AuthStatus status;
  final String? errorMessage;
  final String? userId;
  final String? orgId;
  final String? userName;
  final String? userEmail;

  AuthState({
    required this.status,
    this.errorMessage,
    this.userId,
    this.orgId,
    this.userName,
    this.userEmail,
  });

  factory AuthState.initial() {
    return AuthState(status: AuthStatus.initial);
  }

  AuthState copyWith({
    AuthStatus? status,
    String? errorMessage,
    String? userId,
    String? orgId,
    String? userName,
    String? userEmail,
  }) {
    return AuthState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      userId: userId ?? this.userId,
      orgId: orgId ?? this.orgId,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
    );
  }
}