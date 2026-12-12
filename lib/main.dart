import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/network/api_client.dart';
import 'core/router/app_router.dart';
import 'core/storage/token_storage.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/app_loader.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/presentation/auth_provider.dart';
import 'features/home/data/home_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final tokenStorage = TokenStorage();
  final dio = ApiClient.create(tokenStorage);
  final authRepository = AuthRepository(dio, tokenStorage);
  final homeRepository = HomeRepository(dio);
  final authProvider = AuthProvider(authRepository)..restoreSession();
  final appRouter = AppRouter(authProvider);

  runApp(
    MultiProvider(
      providers: [
        Provider<TokenStorage>.value(value: tokenStorage),
        Provider<AuthRepository>.value(value: authRepository),
        Provider<HomeRepository>.value(value: homeRepository),
        ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
        Provider<AppRouter>.value(value: appRouter),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appRouter = context.read<AppRouter>();

    return MaterialApp.router(
      title: 'Flutter Provider Template',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      routerConfig: appRouter.router,
      builder: (context, child) {
        final isInitializing = context.select<AuthProvider, bool>(
          (provider) => provider.isInitializing,
        );
        if (isInitializing) {
          return const Scaffold(
            body: AppLoader(message: 'Restoring session...'),
          );
        }
        return child ?? const SizedBox.shrink();
      },
    );
  }
}
