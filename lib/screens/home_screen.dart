import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_api.dart';

class HomeScreen extends StatelessWidget {
  final String role;
  const HomeScreen({required this.role, super.key});

  @override
  Widget build(BuildContext context) {
    final api = SupabaseApi();

    return Scaffold(
      appBar: AppBar(
        title: Text('Home - $role'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
            onPressed: () async {
              await Supabase.instance.client.auth.signOut();
              if (context.mounted) {
                // Limpia todo y vuelve al login ('/')
                Navigator.of(
                  context,
                ).pushNamedAndRemoveUntil('/', (route) => false);
              }
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Acciones por rol con mejor spacing
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                if (role == 'empleador') ...[
                  FilledButton(
                    onPressed: () => Navigator.pushNamed(context, '/publish'),
                    child: const Text('Publicar Trabajo'),
                  ),
                  OutlinedButton(
                    onPressed: () => Navigator.pushNamed(context, '/jobs'),
                    child: const Text('Trabajos Publicados'),
                  ),
                ],
                if (role == 'trabajador') ...[
                  FilledButton(
                    onPressed: () => Navigator.pushNamed(context, '/jobs'),
                    child: const Text('Buscar Trabajos'),
                  ),
                  OutlinedButton(
                    onPressed: () => Navigator.pushNamed(context, '/history'),
                    child: const Text('Historial'),
                  ),
                ],
                if (role == 'admin') ...[
                  FilledButton.tonal(
                    onPressed: () => Navigator.pushNamed(context, '/admin'),
                    child: const Text('Panel Admin'),
                  ),
                ],
              ],
            ),

            const SizedBox(height: 16),
            Text(
              'Trabajos disponibles',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),

            // Lista con Cards
            Expanded(
              child: FutureBuilder(
                future: api.listJobs(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final jobs = snapshot.data as List;

                  return ListView.builder(
                    itemCount: jobs.length,
                    itemBuilder: (_, i) {
                      final j = jobs[i] as Map<String, dynamic>;
                      final title = j['title'] ?? 'Sin título';
                      final location = j['location'] ?? '';
                      final requiredExp =
                          j['required_experience'] ??
                          j['requiredExperience'] ??
                          '';
                      final salary = (j['salary'] ?? '').toString();

                      return Card(
                        child: ListTile(
                          leading: const CircleAvatar(
                            child: Icon(Icons.work_outline),
                          ),
                          title: Text(
                            title,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          subtitle: Text(
                            [
                              requiredExp,
                              location,
                            ].where((s) => s.toString().isNotEmpty).join(' • '),
                          ),
                          trailing: Chip(
                            label: Text(salary.isEmpty ? '-' : salary),
                          ),
                          onTap: () => Navigator.pushNamed(context, '/jobs'),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
