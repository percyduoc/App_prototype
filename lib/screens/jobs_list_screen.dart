// lib/screens/jobs_list_screen.dart
import 'package:flutter/material.dart';
import '../services/supabase_api.dart';
import '../models/job.dart';
import 'job_detail_modal.dart';

class JobsListScreen extends StatelessWidget {
  const JobsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final api = SupabaseApi();
    return Scaffold(
      appBar: AppBar(title: const Text('Trabajos')),
      body: FutureBuilder(
        future: api.listJobs(), // List<Map<String, dynamic>>
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final raw = (snapshot.data as List).cast<Map<String, dynamic>>();
          final jobs = raw.map(Job.fromMap).toList();

          return ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            itemCount: jobs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 6),
            itemBuilder: (_, i) => _JobCard(job: jobs[i]),
          );
        },
      ),
    );
  }
}

class _JobCard extends StatelessWidget {
  final Job job;
  const _JobCard({required this.job});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      // Toma shape, color y elevation del cardTheme global
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => showDialog(
          context: context,
          builder: (_) => JobDetailModal(job: job),
        ),
        child: Padding(
          // Un poco de aire dentro de la tarjeta
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Título
              Text(
                job.title,
                style: textTheme.titleMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),

              // Ubicación
              Row(
                children: [
                  const Icon(Icons.place_outlined, size: 16),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      job.location,
                      style: textTheme.bodyMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // Chips con info rápida (salario + experiencia)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _InfoChip(icon: Icons.payments_outlined, label: job.salary),
                  if (job.requiredExperience.isNotEmpty)
                    _InfoChip(
                      icon: Icons.badge_outlined,
                      label: job.requiredExperience,
                    ),
                ],
              ),

              const SizedBox(height: 10),

              // Botón de acción alineado a la derecha
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: () => showDialog(
                      context: context,
                      builder: (_) => JobDetailModal(job: job),
                    ),
                    icon: const Icon(Icons.visibility_outlined),
                    label: const Text('Ver detalles'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 16),
      label: Text(label),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
      visualDensity: VisualDensity.compact,
    );
  }
}
