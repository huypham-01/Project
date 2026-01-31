class UserModell {
  final int id;
  final String name;
  final String email;
  final String token;

  UserModell({
    required this.id,
    required this.name,
    required this.email,
    required this.token,
  });

  factory UserModell.fromJson(Map<String, dynamic> json) {
    return UserModell(
      id: json['user']['id'],
      name: json['user']['name'],
      email: json['user']['email'],
      token: json['token'],
    );
  }
}

///////
class UserModel {
  final String uuid;
  final String username;
  final String email;

  UserModel({
    required this.uuid,
    required this.username,
    required this.email,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uuid: json['value'],
      username: json['username'],
      email: json['email'],
    );
  }
}

