import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:app_links/app_links.dart';
import 'routes.dart';
import 'screens/reset_password_screen.dart';

import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://eabwlswcazjzhxtpheye.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVhYndsc3djYXpqemh4dHBoZXllIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTk3NjI4ODUsImV4cCI6MjA3NTMzODg4NX0.8HbaBPrhrwKclsL19b5VhTaAnZXMc1vQmfXwCxXdugk',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'App Prototype',
      themeMode: ThemeMode.system,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        scaffoldBackgroundColor: const Color(0xFFF6F7FB),
        appBarTheme: const AppBarTheme(elevation: 0, centerTitle: false),

        cardTheme: CardThemeData(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          color: Colors.white,
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        textTheme: const TextTheme(
          titleLarge: TextStyle(fontWeight: FontWeight.w700),
          titleMedium: TextStyle(fontWeight: FontWeight.w600),
          bodyMedium: TextStyle(height: 1.2),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      navigatorKey: navigatorKey,
      home: const AuthGate(),
      onGenerateRoute: RouteGenerator.generateRoute,
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});
  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  StreamSubscription<Uri>? _linkSub;
  late final GoTrueClient _auth;
  late final AppLinks _appLinks;

  bool _navigating = false;
  void _safeNav(void Function() nav) {
    if (_navigating || !mounted) return;
    _navigating = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      nav();
      _navigating = false;
    });
  }

  void _goLogin() {
    debugPrint('NAV -> Login');
    _safeNav(
      () => navigatorKey.currentState!.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (r) => false,
      ),
    );
  }

  void _goHome(String role) {
    debugPrint('NAV -> Home (role=$role)');
    _safeNav(
      () => navigatorKey.currentState!.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => HomeScreen(role: role)),
        (r) => false,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _auth = Supabase.instance.client.auth;
    _appLinks = AppLinks();

    // Deep links (incluye inicial si se crea temprano)
    _linkSub = _appLinks.uriLinkStream.listen((uri) async {
      debugPrint('DeepLink recibido: $uri');
      await _handleUri(uri);
    });

    _auth.onAuthStateChange.listen((data) async {
      final event = data.event;
      final session = data.session;
      debugPrint('AuthChange: $event, session? ${session != null}');

      if (event == AuthChangeEvent.passwordRecovery) {
        // Abre pantalla para definir nueva contraseña
        navigatorKey.currentState!.push(
          MaterialPageRoute(builder: (_) => const ResetPasswordScreen()),
        );
        return;
      }

      if (event == AuthChangeEvent.signedIn && session != null) {
        await _afterSignIn(session);
      } else if (event == AuthChangeEvent.signedOut) {
        _goLogin();
      }
    });

    // Chequeo de sesión inicial (diferido)
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final hasSession = _auth.currentSession != null;
      debugPrint('Bootstrap session? $hasSession');
      if (hasSession) {
        await _afterSignIn(_auth.currentSession!);
      } else {
        _goLogin();
      }
    });
  }

  Future<void> _handleUri(Uri uri) async {
    debugPrint('handleUri -> $uri');
    // intenta ambos métodos según subversión
    try {
      await _auth.getSessionFromUrl(uri);
      debugPrint('getSessionFromUrl OK');
      return;
    } catch (e) {
      debugPrint('getSessionFromUrl falló: $e');
    }
    try {
      await _auth.exchangeCodeForSession(uri.toString());
      debugPrint('exchangeCodeForSession OK');
    } catch (e) {
      debugPrint('exchangeCodeForSession falló: $e');
      _goLogin();
    }
  }

  Future<void> _afterSignIn(Session session) async {
    final user = session.user;
    String role = 'trabajador';

    try {
      // 1) Leer fila en tu tabla 'users'
      final existing = await Supabase.instance.client
          .from('users')
          .select('id, role')
          .eq('id', user.id) // auth.users.id (UUID)
          .maybeSingle()
          .timeout(const Duration(seconds: 3));

      // 2) Tomar metadata del user (solo para primer registro)
      final meta = user.userMetadata ?? {};
      final metaRole = (meta['role'] as String?)?.toLowerCase();

      if (existing == null) {
        // Solo permitimos trabajador/empleador al CREAR
        final newRole = (metaRole == 'empleador' || metaRole == 'trabajador')
            ? metaRole!
            : 'trabajador';

        await Supabase.instance.client.from('users').insert({
          'id': user.id, // UUID
          'email': user.email,
          'name': '', // luego lo completas en perfil
          'role': newRole,
          'created_at': DateTime.now().toIso8601String(),
        });

        role = newRole;
      } else {
        // Si ya existe, el rol lo define la DB
        role = (existing['role'] as String?) ?? role;
      }
    } catch (e) {
      debugPrint('Lectura/creación de users falló: $e');
    }

    debugPrint('afterSignIn -> goHome(role=$role)');
    _goHome(role);
  }

  @override
  void dispose() {
    _linkSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
