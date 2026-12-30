import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'providers/admin_data_provider.dart';
import 'providers/app_data_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/admin/admin_shell.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';
import 'services/api_client.dart';
import 'services/local_storage.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SeniorSyncApp());
}

class SeniorSyncApp extends StatelessWidget {
  final bool skipAutoInit;

  const SeniorSyncApp({super.key, this.skipAutoInit = false});

  @override
  Widget build(BuildContext context) {
    final storage = LocalStorage();
    final apiClient = ApiClient(baseUrl: LocalStorage.defaultAndroidBaseUrl);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) {
            final p = SettingsProvider(storage: storage, apiClient: apiClient);
            if (!skipAutoInit) p.load();
            return p;
          },
        ),
        ChangeNotifierProvider(
          create: (_) {
            final p = AuthProvider(apiClient: apiClient, storage: storage);
            if (!skipAutoInit) p.restoreSession();
            return p;
          },
        ),
        ChangeNotifierProvider(
          create: (_) => AppDataProvider(apiClient: apiClient),
        ),
        ChangeNotifierProvider(
          create: (_) => AdminDataProvider(apiClient: apiClient),
        ),
      ],
      child: Consumer2<SettingsProvider, AuthProvider>(
        builder: (context, settings, auth, _) {
          // Role-based redirect after login/registration or session restore.
          final Widget homeScreen;
          if (!auth.isAuthenticated) {
            homeScreen = const LoginScreen();
          } else if (auth.isAdmin) {
            homeScreen = const AdminShell();
          } else {
            homeScreen = const MainShell();
          }

          return MaterialApp(
            title: 'SeniorSync',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.buildTheme(highContrast: settings.highContrast),
            builder: (context, child) {
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(settings.textScale),
                ),
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: homeScreen,
          );
        },
      ),
    );
  }
}
