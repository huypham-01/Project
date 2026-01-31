class AuthTokenEntity {
  final String accessToken;
  final int expiresIn;

  AuthTokenEntity({
    required this.accessToken,
    required this.expiresIn,
  });
}