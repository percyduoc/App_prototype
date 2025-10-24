import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/mock_api.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final api = Provider.of<MockApi>(context);
    return Scaffold(
      appBar: AppBar(title: Text('Admin')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Text('Usuarios:'),
            Expanded(
              child: ListView.builder(
                itemCount: api.users.length,
                itemBuilder: (_, i) => ListTile(
                  title: Text(api.users[i].name),
                  subtitle: Text(api.users[i].role),
                ),
              ),
            ),
            SizedBox(height: 8),
            Text('Trabajos:'),
            Expanded(
              child: ListView.builder(
                itemCount: api.jobs.length,
                itemBuilder: (_, i) => ListTile(title: Text(api.jobs[i].title)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
