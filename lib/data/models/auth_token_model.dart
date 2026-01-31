class AuthTokenModel {
  final String accessToken;
  final int expiresIn;

  AuthTokenModel({required this.accessToken, required this.expiresIn});

  factory AuthTokenModel.fromJson(Map<String, dynamic> json) {
    return AuthTokenModel(
      accessToken: json['accessToken'],
      expiresIn: json['expires_in'],
    );
  }
}

class AuthUserModel {
  final String sub;
  final String username;
  final List<String> roles;

  AuthUserModel({
    required this.sub,
    required this.username,
    required this.roles,
  });

  bool get isAdmin => roles.contains('admin');
}
