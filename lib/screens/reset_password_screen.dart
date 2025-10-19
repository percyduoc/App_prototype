
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});
  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _pass1 = TextEditingController();
  final _pass2 = TextEditingController();
  bool _loading = false;
  String? _msg;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nueva contraseña')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (_msg != null) ...[
              Text(_msg!, style: TextStyle(color: _msg!.startsWith('Error') ? Colors.red : Colors.green)),
              const SizedBox(height: 8),
            ],
            TextField(obscureText: true, controller: _pass1, decoration: const InputDecoration(labelText: 'Contraseña nueva')),
            const SizedBox(height: 8),
            TextField(obscureText: true, controller: _pass2, decoration: const InputDecoration(labelText: 'Repite la contraseña')),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loading ? null : _setNewPassword,
              child: _loading ? const CircularProgressIndicator() : const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _setNewPassword() async {
    final p1 = _pass1.text;
    final p2 = _pass2.text;
    if (p1.isEmpty || p2.isEmpty) { setState(() => _msg = 'Completa ambos campos'); return; }
    if (p1 != p2) { setState(() => _msg = 'No coinciden'); return; }
    if (p1.length < 8) { setState(() => _msg = 'Mínimo 8 caracteres'); return; }

    setState(() { _loading = true; _msg = null; });
    try {
      await Supabase.instance.client.auth.updateUser(UserAttributes(password: p1));
      setState(() => _msg = 'Contraseña actualizada. Inicia sesión.');
      if (mounted) Navigator.of(context).pop(); // vuelve al login/home
    } on AuthException catch (e) {
      setState(() => _msg = 'Error: ${e.message}');
    } catch (e) {
      setState(() => _msg = 'Error: $e');
    } finally {
      setState(() => _loading = false);
    }
  }
}
