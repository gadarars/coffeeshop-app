import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'firebase_options.dart';
import 'pulsing_logo.dart';
import 'screens/auth_screen.dart';
import 'services/presence_service.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  if (FirebaseAuth.instance.currentUser != null) {
    PresenceService.start(); // returning user
  }
  runApp(const CoffeeShopApp());
}


class CoffeeShopApp extends StatefulWidget {
  const CoffeeShopApp({super.key});

  @override
  State<CoffeeShopApp> createState() => _CoffeeShopAppState();
}

class _CoffeeShopAppState extends State<CoffeeShopApp>
    with WidgetsBindingObserver {
  ThemeMode _themeMode = ThemeMode.light;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    debugPrint('Lifecycle: $state');
    if (state == AppLifecycleState.resumed) {
      PresenceService.setOnline();
    } else if (state == AppLifecycleState.paused) {
      PresenceService.setOffline();
    }
  }

  void _toggleTheme() {
    setState(() {
      if (_themeMode == ThemeMode.light) {
        _themeMode = ThemeMode.dark;
      } else {
        _themeMode = ThemeMode.light;
      }
    });
  }


  late final GoRouter _router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => StartScreen(onToggleTheme: _toggleTheme),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF6F4E37); // coffee brown

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      theme: ThemeData(colorSchemeSeed: seed),
      darkTheme: ThemeData(
        colorSchemeSeed: seed,
        brightness: Brightness.dark,
      ),
      themeMode: _themeMode,
    );
  }
}

class StartScreen extends StatelessWidget {
  const StartScreen({super.key, required this.onToggleTheme});

  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.primary,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const PulsingLogo(),
              const SizedBox(height: 16),
              Text(
                'Coffee Shop',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: colors.onPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Freshly brewed, just for you',
                style: TextStyle(color: colors.onPrimary),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  if (FirebaseAuth.instance.currentUser == null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AuthScreen(),
                      ),
                    );
                  } else {
                    openAfterAuth(context, replace: false);
                  }
                },
                child: const Text('Get Started'),
              ),
              TextButton(
                onPressed: onToggleTheme,
                child: Text(
                  'Toggle theme',
                  style: TextStyle(color: colors.onPrimary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}