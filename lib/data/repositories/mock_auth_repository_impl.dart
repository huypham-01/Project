
// import 'package:todo/data/datasource/remote/mock_api_client.dart';

// import '../../../domain/entities/user.dart';
// import '../../../domain/repositories/auth_repository.dart';
// import '../../services/secure_storage_service.dart';

// class MockAuthRepositoryImpl implements AuthRepository {
//   final MockApiClient apiClient;
//   final SecureStorageService secureStorage;

//   MockAuthRepositoryImpl({
//     required this.apiClient,
//     required this.secureStorage,
//   });

//   @override
//   Future<User> login(String email, String password) async {
//     final result = await apiClient.post('login', {
//       'email': email,
//       'password': password,
//     });

//     // Nếu API mock ném exception thì lên trên sẽ catch
//     final token = result['token'] as String;
//     final userJson = result['user'] as Map<String, dynamic>;

//     // lưu token + role vào secure storage để route guard hoạt động
//     await secureStorage.saveToken(token);
//     await secureStorage.saveRole(userJson['role'] ?? 'viewer');

//     return User(
//       id: userJson['id'] as int,
//       name: userJson['name'] as String,
//       email: userJson['email'] as String,
//       token: token,
//     );
//   }
// }
