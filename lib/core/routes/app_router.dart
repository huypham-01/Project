import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:todo/domain/usecases/get_histories_usecase.dart';
import 'package:todo/domain/usecases/user_usecase.dart';
import 'package:todo/presentation/screens/screen/create_project_screen.dart';
import 'package:todo/presentation/screens/screen/edit_quick_access_screen.dart';
import '../../../presentation/screens/login_screen.dart';
import '../../auth_gate.dart';
import '../../data/datasource/attachment_remote_datasource.dart';
import '../../data/datasource/comment_remote_datasource.dart';
import '../../data/datasource/history_remote_datasource.dart';
import '../../data/datasource/spacedetails/task_remote_datasource.dart';
import '../../data/datasource/subtask_remote_datasource.dart';
import '../../data/datasource/user_remote_datasource.dart';
import '../../data/repositories/attachment_repository_impl.dart';
import '../../data/repositories/comment_repository_impl.dart';
import '../../data/repositories/history_repository_impl.dart';
import '../../data/repositories/subtask_repository_impl.dart';
import '../../data/repositories/task_repository_impl.dart';
import '../../data/repositories/user_repository_impl.dart';
import '../../domain/usecases/get_attachments_usecase.dart';
import '../../domain/usecases/comment_usecase.dart';
import '../../domain/usecases/get_subtasks_usecase.dart';
import '../../domain/usecases/task_detail_usecase.dart';
import '../../navigation_screen.dart';
import '../../presentation/providers/task_detail_provider.dart';
import '../../presentation/screens/change_password_screen.dart';
import '../../presentation/screens/screen/profile_screen.dart';
import '../../presentation/screens/screen/space_detail_screen.dart';
import '../../presentation/screens/task_detail_view.dart';
import '../../services/network_service.dart';
import 'route_guard.dart';
import 'route_names.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    print('⚡ generateRoute called with: ${settings.name}');
    switch (settings.name) {
      case RouteNames.login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case RouteNames.changePass:
        return MaterialPageRoute(builder: (_) => const ChangePasswordScreen());

      case RouteNames.home:
        return RouteGuard.guardRoute(settings, (_) => const NavigationScreen());

      case RouteNames.profile:
        return RouteGuard.guardRoute(settings, (_) => const ProfileScreen());

      case RouteNames.createProject:
        return RouteGuard.guardRoute(
          settings,
          (_) => const CreateProjectScreen(),
        );

      case RouteNames.issueDetail:
        final args = settings.arguments as Map<String, dynamic>;

        final String taskKey = args['taskKey'];
        final String taskUuid = args['taskUuid'];
        final bool isParent = args['isParent'];
        return MaterialPageRoute(
          builder: (_) => ChangeNotifierProvider(
            create: (_) => TaskDetailProvider(
              TaskDetailUseCase(
                TaskRepositoryImpl(TaskRemoteDatasourceImpl(NetworkService())),
              ),
              GetAttachmentsUseCase(
                AttachmentRepositoryImpl(
                  AttachmentRemoteDatasourceImpl(NetworkService()),
                ),
              ),
              GetSubTasksUseCase(
                SubtaskRepositoryImpl(
                  SubtaskRemoteDatasourceImpl(NetworkService()),
                ),
              ),
              CommentsUseCase(
                CommentRepositoryImpl(
                  CommentRemoteDatasourceImpl(NetworkService()),
                ),
              ),
              GetHistoriesUseCase(
                HistoryRepositoryImpl(
                  HistoryRemoteDatasourceImpl(NetworkService()),
                ),
              ),
              UsersUseCase(
                UserRepositoryImpl(UserRemoteDatasourceImpl(NetworkService())),
              ),
            )..load(taskKey),
            child: TaskDetailView(
              taskKey: taskKey,
              spaceUuid: taskUuid,
              isParent: isParent,
            ),
          ),
        );

      case RouteNames.editQuickAccess:
        return RouteGuard.guardRoute(
          settings,
          (_) => const EditQuickAccessScreen(),
        );

      case RouteNames.spaceDetail:
        final args = settings.arguments as Map<String, dynamic>?;

        if (args == null || !args.containsKey('id')) {
          return MaterialPageRoute(
            builder: (_) => const Scaffold(
              body: Center(child: Text('❌ Thiếu tham số SpaceDetail')),
            ),
          );
        }

        return RouteGuard.guardRoute(
          settings,
          (_) => SpaceDetailScreen(
            spaceUuid: args['spaceUuid'] ?? '',
            projectKey: args['id'],
            projectTitle: args['title'] ?? 'No title',
          ),
        );

      default:
        return MaterialPageRoute(
          builder: (_) =>
              const Scaffold(body: Center(child: Text('404 - Page not found'))),
        );
    }
  }
}
