// lib/services/supabase_api.dart
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user.dart';
import '../models/application.dart';

class SupabaseApi {
  final supabase = Supabase.instance.client;

  Future<void> ensureUsersRow({
    required String id,
    required String email,
    required String role, // 'trabajador' | 'empleador'
    String name = '',
  }) async {
    try {
      // 0) ¿Existe por id?
      final byId = await supabase
          .from('users')
          .select('id, role, email')
          .eq('id', id)
          .maybeSingle();

      if (byId != null) {
        // Actualiza campos básicos si cambian (sin tocar role)
        final updates = <String, dynamic>{};
        if ((byId['email'] as String?) != email) updates['email'] = email;
        if (name.isNotEmpty) updates['name'] = name;
        if (updates.isNotEmpty) {
          await supabase.from('users').update(updates).eq('id', id);
        }
        return;
      }

      // 1) Antes de insertar, valida si hay otra fila con el mismo email (colisión del UNIQUE)
      final byEmail = await supabase
          .from('users')
          .select('id')
          .eq('email', email)
          .maybeSingle();

      if (byEmail != null && byEmail['id'] != id) {
        // No podemos "mover" esa fila a tu id debido a RLS (auth.uid() ≠ id de esa fila).
        // Informamos claramente el problema.
        throw Exception(
          'Ya existe un perfil en public.users con este email pero con otro ID.\n'
          'Solución rápida: elimina/ajusta esa fila o quita el UNIQUE(email).',
        );
      }

      // 2) Insert seguro (si role inválido, forzar a trabajador)
      final safeRole = (role == 'empleador' || role == 'trabajador')
          ? role
          : 'trabajador';
      await supabase
          .from('users')
          .insert({
            'id': id,
            'email': email,
            'name': name,
            'role': safeRole,
            'created_at': DateTime.now().toIso8601String(),
          })
          .select()
          .single();
    } on PostgrestException catch (e) {
      // Diagnóstico útil en consola
      debugPrint(
        'PG ERROR ensureUsersRow => code=${e.code} message=${e.message} details=${e.details} hint=${e.hint}',
      );
      rethrow;
    }
  }

  Future<AuthResponse> signUpWithCredentials({
    required String email,
    required String password,
    required String role, // 'trabajador' | 'empleador'
    String name = '',
  }) async {
    final res = await supabase.auth.signUp(
      email: email,
      password: password,
      data: {'role': role, if (name.isNotEmpty) 'name': name},
      emailRedirectTo: 'myapp://auth-callback',
    );

    final newUser = res.user;
    if (newUser != null) {
      await ensureUsersRow(
        id: newUser.id,
        email: email,
        role: role,
        name: name,
      );
    }

    return res;
  }

  /// Sign in y asegura la fila en public.users.
  Future<void> signInAndProvision({
    required String email,
    required String password,
    String fallbackRole = 'trabajador',
    String name = '',
  }) async {
    final res = await supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
    final user = res.user;
    if (user == null) return;

    await ensureUsersRow(
      id: user.id,
      email: user.email ?? email,
      role: fallbackRole,
      name: name,
    );
  }

  /// Obtiene el rol actual desde DB. Si falla, 'trabajador'.
  Future<String> fetchCurrentRole() async {
    try {
      final uid = supabase.auth.currentUser?.id;
      if (uid == null) return 'trabajador';
      final row = await supabase
          .from('users')
          .select('role')
          .eq('id', uid)
          .maybeSingle();
      return (row?['role'] as String?) ?? 'trabajador';
    } on PostgrestException catch (e) {
      debugPrint(
        'PG ERROR fetchCurrentRole => code=${e.code} message=${e.message}',
      );
      return 'trabajador';
    }
  }

  // ======= (lo tuyo de antes) =======

  Future<UserModel?> login(String email) async {
    final res = await supabase
        .from('users')
        .select()
        .eq('email', email)
        .maybeSingle();

    if (res == null) return null;
    return UserModel(
      id: res['id'],
      name: res['name'],
      email: res['email'],
      role: res['role'],
    );
  }

  Future<void> registerUser(UserModel user) async {
    await ensureUsersRow(
      id: user.id,
      email: user.email,
      role: user.role,
      name: user.name,
    );
  }

  Future<List<Map<String, dynamic>>> listJobs() async {
    final res = await supabase
        .from('jobs')
        .select()
        .order('id', ascending: false);
    return List<Map<String, dynamic>>.from(res);
  }

  Future<Map<String, dynamic>> publishJob({
    required String employerId,
    required String title,
    required String requiredExperience,
    required String description,
    required String salary,
    required String location,
  }) async {
    final inserted = await supabase
        .from('jobs')
        .insert({
          'employer_id': employerId,
          'title': title,
          'required_experience': requiredExperience,
          'description': description,
          'salary': salary,
          'location': location,
        })
        .select()
        .single();
    return inserted;
  }

  Future<void> applyToJob({
    required int jobId,
    required String workerId,
    required String cover,
  }) async {
    await supabase.from('applications').insert({
      'job_id': jobId,
      'worker_id': workerId,
      'cover_letter': cover,
      'status': 'applied',
      'applied_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<ApplicationModel>> getMyApplications() async {
    final uid = supabase.auth.currentUser?.id;
    if (uid == null) {
      throw Exception('No hay usuario autenticado');
    }
    final res = await supabase
        .from('applications')
        .select('id, status, applied_at, jobs:job_id (title, location)')
        .eq('worker_id', uid)
        .order('applied_at', ascending: false);

    return (res as List)
        .map((m) => ApplicationModel.fromMap(m as Map<String, dynamic>))
        .toList();
  }

  Future<List<ApplicationModel>> getApplicantsForJob(int jobId) async {
    final res = await supabase
        .from('applications')
        .select('id, status, applied_at, users:worker_id (name, email)')
        .eq('job_id', jobId)
        .order('applied_at', ascending: false);

    return (res as List)
        .map((m) => ApplicationModel.fromMap(m as Map<String, dynamic>))
        .toList();
  }

  Future<void> acceptApplicant(int applicationId) async {
    await supabase
        .from('applications')
        .update({'status': 'accepted'})
        .eq('id', applicationId);
  }
}
