import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:todo/core/constants/notification_permission.dart';
import 'package:todo/core/notifications/notification_service.dart';
import 'package:todo/core/routes/app_router.dart';
import 'package:todo/core/routes/route_names.dart';
import 'package:todo/data/datasource/lead_remote_datasource.dart';
import 'package:todo/data/datasource/space_remote_datasource.dart';
import 'package:todo/data/datasource/status_remote_datasource.dart';
import 'package:todo/data/datasource/type_remote_datasource.dart';
import 'package:todo/data/repositories/lead_repository_impl.dart';
import 'package:todo/data/repositories/space_repository_impl.dart';
import 'package:todo/data/repositories/status_repository_impl.dart';
import 'package:todo/data/repositories/type_repository_impl.dart';
import 'package:todo/domain/usecases/get_leads_usecase.dart';
import 'package:todo/domain/usecases/spaces_usecase.dart';
import 'package:todo/domain/usecases/get_statuses_usecase.dart';
import 'package:todo/domain/usecases/get_types_usecase.dart';
import 'package:todo/presentation/providers/lead_provider.dart';
import 'package:todo/presentation/providers/space_provider.dart';
import 'package:todo/presentation/providers/status_provider.dart';
import 'package:todo/presentation/providers/type_provider.dart';
import 'package:todo/services/fcm_service.dart';
import 'package:todo/services/network_service.dart';
import 'package:todo/services/secure_storage_service.dart';
import 'package:todo/services/update_service.dart';
import 'core/constants/helper.dart';
import 'data/datasource/auth_remote_datasource.dart';
import 'data/datasource/notification_remote_datasource.dart';
import 'data/datasource/ranking_remote_datasource.dart';
import 'data/datasource/spacedetails/summary_remote_datasource.dart';
import 'data/datasource/spacedetails/task_remote_datasource.dart';
import 'data/datasource/task_all_datasource.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/notification_repository_impl.dart';
import 'data/repositories/ranking_repository_impl.dart';
import 'data/repositories/space_dashboard_repository_impl.dart';
import 'data/repositories/task_all_repository_impl.dart';
import 'data/repositories/task_repository_impl.dart';
import 'domain/usecases/get_my_notifications_usecase.dart';
import 'domain/usecases/get_ranking_dashboard_usecase.dart';
import 'domain/usecases/get_space_dashboard_usecase.dart';
import 'domain/usecases/task_all_usecase.dart';
import 'domain/usecases/tasks_usecase.dart';
import 'domain/usecases/auth_user.dart';
import 'generated/app_localizations.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/language_provider.dart';
import 'presentation/providers/notification_provider.dart';
import 'presentation/providers/ranking_provider.dart';
import 'presentation/providers/space_dashboard_provider.dart';
import 'presentation/providers/task_all_provider.dart';
import 'presentation/providers/task_provider.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();

  debugPrint('📩 Background message: ${message.messageId}');
  debugPrint('📦 Data: ${message.data}');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await NotificationService.init();
  final secureStorage = SecureStorageService();
  final token = await secureStorage.getAccessToken();

  final bool isAuthenticated =
      token != null && token.isNotEmpty && !TokenUtils.isExpired(token);
  // Đăng ký handler background TRƯỚC runApp
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  NotificationPermission.request();
  FcmService.getToken();
  FcmService.listenTokenRefresh();

  // final secureStorage = SecureStorageService();
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    final notification = message.notification;
    if (notification != null) {
      NotificationService.show(
        title: notification.title ?? 'No title',
        body: notification.body ?? 'No body',
      );
    }
  });

  runApp(AppRoot(isAuthenticated: isAuthenticated));
}

class AppRoot extends StatefulWidget {
  final bool isAuthenticated;
  const AppRoot({super.key, required this.isAuthenticated});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  bool _checkedUpdate = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // đảm bảo chỉ check 1 lần
    if (!_checkedUpdate) {
      _checkedUpdate = true;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        final context = navigatorKey.currentContext;
        if (context != null) {
          UpdateService.checkForUpdate(context);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MyApp(isAuthenticated: widget.isAuthenticated);
  }
}

class MyApp extends StatelessWidget {
  final bool isAuthenticated;
  const MyApp({super.key, required this.isAuthenticated});

  @override
  Widget build(BuildContext context) {
    final networkService = NetworkService();
    final secureStorage = SecureStorageService();
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(
            authUser: AuthUser(
              AuthRepositoryImpl(AuthRemoteDatasourceImpl(networkService)),
            ),
            storage: secureStorage,
            initialAuth: isAuthenticated,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => SpaceProvider(
            GetSpacesUseCase(
              SpaceRepositoryImpl(SpaceRemoteDataSourceImpl(networkService)),
            ),
            CreateSpaceUseCase(
              SpaceRepositoryImpl(SpaceRemoteDataSourceImpl(networkService)),
            ),
            SetSpaceUsersUseCase(
              SpaceRepositoryImpl(SpaceRemoteDataSourceImpl(networkService)),
            ),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => TypeProvider(
            GetTypesUseCase(
              TypeRepositoryImpl(TypeRemoteDataSourceImpl(networkService)),
            ),
          )..loadTypes(),
        ),
        ChangeNotifierProvider(
          create: (_) => StatusProvider(
            GetStatusesUseCase(
              StatusRepositoryImpl(StatusRemoteDataSourceImpl(networkService)),
            ),
          )..loadStatuses(),
        ),
        ChangeNotifierProvider(
          create: (_) => LeadProvider(
            GetLeadsUseCase(
              LeadRepositoryImpl(LeadRemoteDataSourceImpl(networkService)),
            ),
          )..loadLeads(),
        ),
        ChangeNotifierProvider(
          create: (_) => SpaceDashboardProvider(
            GetSpaceDashboardUseCase(
              SpaceDashboardRepositoryImpl(
                SpaceDashboardRemoteDatasourceImpl(networkService),
              ),
            ),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => TaskProvider(
            TasksUseCase(
              TaskRepositoryImpl(TaskRemoteDatasourceImpl(networkService)),
            ),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => RankingProvider(
            GetRankingDashboardUseCase(
              RankingRepositoryImpl(
                RankingRemoteDatasourceImpl(networkService),
              ),
            ),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => TaskAllProvider(
            GetTaskAllUsecase(
              TaskAllRepositoryImpl(
                TaskAllRemoteDatasourceImpl(networkService),
              ),
            ),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => NotificationProvider(
            GetMyNotificationsUseCase(
              NotificationRepositoryImpl(
                NotificationRemoteDataSourceImpl(networkService),
              ),
            ),
          ),
        ),
      ],
      child: Builder(
        builder: (context) {
          return MaterialApp(
            navigatorKey: navigatorKey,
            debugShowCheckedModeBanner: false,
            locale: context.watch<LanguageProvider>().locale,
            supportedLocales: const [
              Locale('en', ''),
              Locale('vi', ''),
              Locale('zh', 'CN'),
              Locale('zh', 'TW'),
            ],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: ThemeData(
              scaffoldBackgroundColor:
                  Colors.grey[50], // Màu nền mặc định của Scaffold
              useMaterial3: true,
            ),

            // theme: ThemeData(useMaterial3: true),
            // initialRoute: isAuthenticated ? RouteNames.home : RouteNames.login,
            initialRoute: RouteNames.login,
            onGenerateRoute: AppRouter.generateRoute,
          );
        },
      ),
    );
  }
}
