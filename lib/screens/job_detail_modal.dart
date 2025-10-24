// lib/screens/job_detail_modal.dart
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/job.dart';
import '../services/supabase_api.dart';

class JobDetailModal extends StatelessWidget {
  final Job job;
  const JobDetailModal({required this.job, super.key});

  @override
  Widget build(BuildContext context) {
    final api = SupabaseApi();

    return AlertDialog(
      title: Text(job.title),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Empleador ID: ${job.employerId}'),
            const SizedBox(height: 8),
            const Text('Calificación Empleador: Buena'),
            const SizedBox(height: 8),
            Text('Descripción:\n${job.description}'),
            const SizedBox(height: 8),
            Text('Remuneración: ${job.salary}'),
            const SizedBox(height: 8),
            Text('Localización: ${job.location}'),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cerrar'),
        ),
        TextButton(
          onPressed: () async {
            final uid = Supabase.instance.client.auth.currentUser?.id;
            if (uid == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Debes iniciar sesión')),
              );
              return;
            }

            try {
              await api.applyToJob(
                jobId: job.id, // ✅ no uses uid aquí
                workerId: uid, // uuid del usuario
                cover: 'Me interesa mucho, cuento con experiencia.',
              );

              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Postulación enviada')),
              );
              Navigator.pop(context);
            } catch (e) {
              if (!context.mounted) return;
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('Error al postular: $e')));
            }
          },
          child: const Text('Aplicar'),
        ),
      ],
    );
  }
}
