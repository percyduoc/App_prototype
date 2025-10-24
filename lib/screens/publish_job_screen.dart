import 'package:flutter/material.dart';
import '../services/supabase_api.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PublishJobScreen extends StatefulWidget {
  const PublishJobScreen({super.key});

  @override
  _PublishJobScreenState createState() => _PublishJobScreenState();
}

class _PublishJobScreenState extends State<PublishJobScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _exp = TextEditingController();
  final _desc = TextEditingController();
  final _salary = TextEditingController();
  final _location = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final api = SupabaseApi();
    return Scaffold(
      appBar: AppBar(title: Text('Publicar Trabajo')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _title,
                decoration: InputDecoration(labelText: 'Nombre Trabajo'),
              ),
              TextFormField(
                controller: _exp,
                decoration: InputDecoration(labelText: 'Experiencia Requerida'),
              ),
              TextFormField(
                controller: _desc,
                decoration: InputDecoration(labelText: 'Descripción'),
                maxLines: 4,
              ),
              TextFormField(
                controller: _salary,
                decoration: InputDecoration(labelText: 'Primer pago'),
              ),
              TextFormField(
                controller: _location,
                decoration: InputDecoration(labelText: 'Direccion'),
              ),
              SizedBox(height: 12),
              ElevatedButton(
                onPressed: () async {
                  final uid = Supabase.instance.client.auth.currentUser?.id;
                  if (uid == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('No hay sesión activa')),
                    );
                    return;
                  }

                  try {
                    final j = await api.publishJob(
                      employerId: uid,
                      title: _title.text.trim(),
                      requiredExperience: _exp.text.trim(),
                      description: _desc.text.trim(),
                      salary: _salary.text
                          .trim(), // si tu columna es NUMERIC, convierte a número
                      location: _location.text.trim(),
                    );

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Trabajo publicado: ${j['title']}'),
                      ),
                    );
                    Navigator.pop(context);
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error al publicar: $e')),
                    );
                  }
                },
                child: const Text('Publicar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
