import 'dart:convert';
import 'dart:async';

class MockApiClient {
  Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    // mô phỏng delay mạng
    await Future.delayed(const Duration(milliseconds: 700));

    if (endpoint == 'login') {
      final email = data['email'] ?? '';
      final password = data['password'] ?? '';

      // bạn có thể kiểm tra credential để trả lỗi hoặc thành công
      if (email == 'admin' && password == 'admin') {
        return {
          "success": true,
          "token": "mock_token_admin_123",
          "user": {
            "id": 1,
            "name": "Admin Mockkkk",
            "email": email,
            "role": "admin",
          },
        };
      }

      if (email == 'dev@example.com' && password == 'dev123') {
        return {
          "success": true,
          "token": "mock_token_dev_456",
          "user": {
            "id": 2,
            "name": "Dev Mock",
            "email": email,
            "role": "developer",
          },
        };
      }

      // trả lỗi giả
      throw Exception(
        jsonEncode({"success": false, "message": "Invalid credentials (mock)"}),
      );
    }

    // default fake response
    return {"success": true, "data": {}};
  }
}
