import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/services/connectivity_service.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/gallery/providers/gallery_provider.dart';
import 'features/gallery/screens/gallery_screen.dart';
import 'features/splash/splash_screen.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await NotificationService().init();
  await NotificationService().requestPermissions();

  runApp(const ArtivaApp());
}

class ArtivaApp extends StatelessWidget {
  const ArtivaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ConnectivityService()),
        ChangeNotifierProxyProvider<ConnectivityService, AuthProvider>(
          create: (context) =>
              AuthProvider(context.read<ConnectivityService>()),
          update: (context, connectivity, previous) =>
              previous ?? AuthProvider(connectivity),
        ),
        ChangeNotifierProvider(create: (_) => GalleryProvider()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        if (authProvider.user == null && !authProvider.isLoading) {
          return StreamBuilder(
            stream: Stream.value(authProvider.isAuthenticated),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const SplashScreen();
              }

              if (authProvider.isAuthenticated) {
                return const GalleryScreen();
              }

              return const LoginScreen();
            },
          );
        }

        if (authProvider.isAuthenticated) {
          return const GalleryScreen();
        }

        return const LoginScreen();
      },
    );
  }
}
