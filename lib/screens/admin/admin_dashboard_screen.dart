import 'package:flutter/material.dart';
import 'package:viveka_anubhuti/data/repositories/exhibit_repository.dart';
import 'package:viveka_anubhuti/models/exhibit.dart';
import 'package:viveka_anubhuti/screens/admin/exhibit_form_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({
    super.key,
    required this.onLock,
    required this.onDataChanged,
  });

  final VoidCallback onLock;
  final VoidCallback onDataChanged;

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final ExhibitRepository _repository = ExhibitRepository();

  Future<void> _refresh() async {
    setState(() {});
  }

  Future<void> _deleteExhibit(Exhibit exhibit) async {
    if (exhibit.id == null) {
      return;
    }
    await _repository.deleteExhibit(exhibit.id!);
    _refresh();
    widget.onDataChanged();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<Exhibit>>(
        future: _repository.getExhibits(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final exhibits = snapshot.data ?? [];
          if (exhibits.isEmpty) {
            return const Center(child: Text('No exhibits yet.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 80),
            itemCount: exhibits.length,
            itemBuilder: (context, index) {
              final exhibit = exhibits[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  title: Text(exhibit.title),
                  subtitle: Text(exhibit.description),
                  trailing: Wrap(
                    spacing: 8,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () async {
                          final updated = await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ExhibitFormScreen(exhibit: exhibit),
                            ),
                          );
                          if (updated == true) {
                            _refresh();
                            widget.onDataChanged();
                          }
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => _deleteExhibit(exhibit),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final updated = await Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const ExhibitFormScreen()),
          );
          if (updated == true) {
            _refresh();
            widget.onDataChanged();
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Exhibit'),
      ),
      persistentFooterButtons: [
        TextButton.icon(
          onPressed: widget.onLock,
          icon: const Icon(Icons.lock_outline),
          label: const Text('Lock Admin'),
        ),
      ],
    );
  }
}
