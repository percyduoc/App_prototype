// lib/screens/login_screen.dart
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_api.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _api = SupabaseApi();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _pass2Ctrl = TextEditingController();
  final _nameCtrl = TextEditingController();

  final _formLoginKey = GlobalKey<FormState>();
  final _formSignupKey = GlobalKey<FormState>();

  String _selectedRole = 'trabajador'; // trabajador | empleador
  bool _loading = false;
  bool _obscure1 = true;
  bool _obscure2 = true;

  late final TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _pass2Ctrl.dispose();
    _nameCtrl.dispose();
    _tab.dispose();
    super.dispose();
  }

  void _toast(String msg, {bool error = false}) {
    final snack = SnackBar(
      content: Row(
        children: [
          Icon(error ? Icons.error_outline : Icons.check_circle_outline),
          const SizedBox(width: 8),
          Expanded(child: Text(msg)),
        ],
      ),
      behavior: SnackBarBehavior.floating,
      backgroundColor: error ? Colors.redAccent : null,
    );
    ScaffoldMessenger.of(context).showSnackBar(snack);
  }

  Future<void> _doLogin() async {
    if (!_formLoginKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await _api.signInAndProvision(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
        fallbackRole: _selectedRole,
        name: _nameCtrl.text
            .trim(), // por si quieres persistir nombre al loguear
      );

      final role = await _api.fetchCurrentRole();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => HomeScreen(role: role)),
        (r) => false,
      );
    } on PostgrestException catch (e) {
      _toast('DB: ${e.message}\n${e.details ?? ''}', error: true);
    } on AuthException catch (e) {
      _toast(e.message, error: true);
    } catch (e) {
      _toast(e.toString(), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _doSignup() async {
    if (!_formSignupKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final res = await _api.signUpWithCredentials(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
        role: _selectedRole,
        name: _nameCtrl.text.trim(),
      );

      if (res.session != null) {
        final role = await _api.fetchCurrentRole();
        if (!mounted) return;
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => HomeScreen(role: role)),
          (r) => false,
        );
      } else {
        _toast('Cuenta creada. Revisa tu correo para confirmar el acceso.');
      }
    } on PostgrestException catch (e) {
      _toast('DB: ${e.message}\n${e.details ?? ''}', error: true);
    } on AuthException catch (e) {
      _toast(e.message, error: true);
    } catch (e) {
      _toast(e.toString(), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String? _emailValidator(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return 'Ingresa tu email';
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s);
    if (!ok) return 'Email inválido';
    return null;
  }

  String? _passValidator(String? v) {
    if ((v ?? '').isEmpty) return 'Ingresa tu contraseña';
    if ((v!).length < 8) return 'Mínimo 8 caracteres';
    return null;
  }

  String? _pass2Validator(String? v) {
    if ((v ?? '').isEmpty) return 'Repite la contraseña';
    if (v != _passCtrl.text) return 'No coinciden';
    return null;
  }

  String? _nameValidator(String? v) {
    if (_tab.index == 1 && (v ?? '').trim().isEmpty) return 'Ingresa tu nombre';
    return null;
  }

  InputDecoration _dec(String label, {IconData? icon}) {
    return InputDecoration(
      labelText: label,
      prefixIcon: icon != null ? Icon(icon) : null,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      filled: true,
      isDense: true,
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Theme.of(context).colorScheme.primaryContainer,
          ),
          child: Icon(
            Icons.lock_rounded,
            size: 36,
            color: Theme.of(context).colorScheme.onPrimaryContainer,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Bienvenido',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          'Accede o crea tu cuenta',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color:
                (Theme.of(context).textTheme.bodyMedium?.color ??
                        Theme.of(context).colorScheme.onSurface)
                    .withOpacity(0.8),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildRoleChips() {
    return Wrap(
      spacing: 8,
      children: [
        ChoiceChip(
          label: const Text('Trabajador'),
          selected: _selectedRole == 'trabajador',
          onSelected: (_) => setState(() => _selectedRole = 'trabajador'),
        ),
        ChoiceChip(
          label: const Text('Empleador'),
          selected: _selectedRole == 'empleador',
          onSelected: (_) => setState(() => _selectedRole = 'empleador'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Stack(
        children: [
          // Fondo con gradiente suave
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  scheme.primary.withOpacity(0.08),
                  scheme.secondary.withOpacity(0.08),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          // Contenido centrado
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 6),

                      // Tabs
                      Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest
                              .withOpacity(0.5),
                          borderRadius: BorderRadius.circular(12),

                          // pading
                        ),
                        child: TabBar(
                          controller: _tab,
                          indicator: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            borderRadius: BorderRadius.circular(10),

                            // pading
                          ),
                          labelColor: scheme.onPrimary,

                          unselectedLabelColor: scheme.onSurfaceVariant,
                          tabs: const [
                            Tab(text: 'Iniciar sesión'),
                            Tab(text: 'Crear cuenta'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Contenido
                      SizedBox(
                        height: 420,
                        child: TabBarView(
                          controller: _tab,
                          children: [
                            // ======== LOGIN ========
                            Form(
                              key: _formLoginKey,
                              child: Column(
                                children: [
                                  TextFormField(
                                    controller: _emailCtrl,
                                    keyboardType: TextInputType.emailAddress,
                                    validator: _emailValidator,
                                    decoration: _dec(
                                      'Email',
                                      icon: Icons.alternate_email,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  TextFormField(
                                    controller: _passCtrl,
                                    obscureText: _obscure1,
                                    validator: _passValidator,
                                    decoration:
                                        _dec(
                                          'Contraseña',
                                          icon: Icons.lock_outline,
                                        ).copyWith(
                                          suffixIcon: IconButton(
                                            onPressed: () => setState(
                                              () => _obscure1 = !_obscure1,
                                            ),
                                            icon: Icon(
                                              _obscure1
                                                  ? Icons.visibility
                                                  : Icons.visibility_off,
                                            ),
                                          ),
                                        ),
                                  ),
                                  const SizedBox(height: 10),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      'Rol por defecto si no existe perfil:',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.labelMedium,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  _buildRoleChips(),
                                  const Spacer(),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton.icon(
                                      onPressed: _loading ? null : _doLogin,
                                      icon: _loading
                                          ? const SizedBox(
                                              height: 18,
                                              width: 18,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : const Icon(Icons.login),
                                      label: Text(
                                        _loading ? 'Ingresando...' : 'Entrar',
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 14,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // ======== SIGNUP ========
                            Form(
                              key: _formSignupKey,
                              child: Column(
                                children: [
                                  TextFormField(
                                    controller: _nameCtrl,
                                    validator: _nameValidator,
                                    textCapitalization:
                                        TextCapitalization.words,
                                    decoration: _dec(
                                      'Nombre y Apellido',
                                      icon: Icons.person_outline,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  TextFormField(
                                    controller: _emailCtrl,
                                    keyboardType: TextInputType.emailAddress,
                                    validator: _emailValidator,
                                    decoration: _dec(
                                      'Email',
                                      icon: Icons.alternate_email,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  TextFormField(
                                    controller: _passCtrl,
                                    obscureText: _obscure1,
                                    validator: _passValidator,
                                    decoration:
                                        _dec(
                                          'Contraseña (mín. 8)',
                                          icon: Icons.lock_outline,
                                        ).copyWith(
                                          suffixIcon: IconButton(
                                            onPressed: () => setState(
                                              () => _obscure1 = !_obscure1,
                                            ),
                                            icon: Icon(
                                              _obscure1
                                                  ? Icons.visibility
                                                  : Icons.visibility_off,
                                            ),
                                          ),
                                        ),
                                  ),
                                  const SizedBox(height: 12),
                                  TextFormField(
                                    controller: _pass2Ctrl,
                                    obscureText: _obscure2,
                                    validator: _pass2Validator,
                                    decoration:
                                        _dec(
                                          'Repite la contraseña',
                                          icon: Icons.lock_reset_outlined,
                                        ).copyWith(
                                          suffixIcon: IconButton(
                                            onPressed: () => setState(
                                              () => _obscure2 = !_obscure2,
                                            ),
                                            icon: Icon(
                                              _obscure2
                                                  ? Icons.visibility
                                                  : Icons.visibility_off,
                                            ),
                                          ),
                                        ),
                                  ),
                                  const SizedBox(height: 10),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      'Selecciona tu rol',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.labelMedium,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  _buildRoleChips(),
                                  const Spacer(),
                                  SizedBox(
                                    width: double.infinity,
                                    child: FilledButton.icon(
                                      onPressed: _loading ? null : _doSignup,
                                      icon: _loading
                                          ? const SizedBox(
                                              height: 18,
                                              width: 18,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : const Icon(Icons.app_registration),
                                      label: Text(
                                        _loading
                                            ? 'Creando...'
                                            : 'Crear cuenta',
                                      ),
                                      style: FilledButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 14,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
