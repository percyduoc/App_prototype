import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/mock_api.dart';

class ApplicantsListScreen extends StatelessWidget {
  final int jobId;
  const ApplicantsListScreen({required this.jobId, super.key});

  @override
  Widget build(BuildContext context) {
    final api = Provider.of<MockApi>(context);
    return Scaffold(
      appBar: AppBar(title: Text('Aplicantes')),
      body: FutureBuilder(
        future: api.getApplicants(jobId),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return Center(child: CircularProgressIndicator());
          final apps = snapshot.data as List;
          if (apps.isEmpty) return Center(child: Text('Sin aplicantes'));
          return ListView.builder(
            itemCount: apps.length,
            itemBuilder: (_, i) {
              final a = apps[i];
              return ListTile(
                title: Text('Trabajador ID: ${a.workerId}'),
                subtitle: Text('Estado: ${a.status}'),
                trailing: a.status == 'applied'
                    ? ElevatedButton(
                        onPressed: () async {
                          await api.acceptApplicant(a.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Aplicante aceptado')),
                          );
                        },
                        child: Text('Aceptar'),
                      )
                    : Text(a.status),
              );
            },
          );
        },
      ),
    );
  }
}
