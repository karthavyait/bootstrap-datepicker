import 'package:flutter/material.dart';
import 'package:viveka_anubhuti/data/repositories/exhibit_repository.dart';
import 'package:viveka_anubhuti/models/exhibit.dart';
import 'package:viveka_anubhuti/screens/visitor/exhibit_detail_screen.dart';
import 'package:viveka_anubhuti/widgets/exhibit_card.dart';

class VisitorHomeScreen extends StatefulWidget {
  const VisitorHomeScreen({super.key, required this.refreshListenable});

  final ValueListenable<int> refreshListenable;

  @override
  State<VisitorHomeScreen> createState() => _VisitorHomeScreenState();
}

class _VisitorHomeScreenState extends State<VisitorHomeScreen> {
  final ExhibitRepository _repository = ExhibitRepository();
  String _query = '';

  Future<List<Exhibit>> _loadExhibits() async {
    final exhibits = await _repository.getExhibits();
    if (_query.isEmpty) {
      return exhibits;
    }
    final queryLower = _query.toLowerCase();
    return exhibits
        .where((exhibit) =>
            exhibit.title.toLowerCase().contains(queryLower) ||
            exhibit.description.toLowerCase().contains(queryLower))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search exhibits',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (value) {
              setState(() {
                _query = value;
              });
            },
          ),
        ),
        Expanded(
          child: ValueListenableBuilder<int>(
            valueListenable: widget.refreshListenable,
            builder: (context, value, child) {
              return FutureBuilder<List<Exhibit>>(
                future: _loadExhibits(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final exhibits = snapshot.data ?? [];
                  if (exhibits.isEmpty) {
                    return const Center(child: Text('No exhibits found.'));
                  }
                  return ListView.builder(
                    itemCount: exhibits.length,
                    itemBuilder: (context, index) {
                      final exhibit = exhibits[index];
                      return ExhibitCard(
                        exhibit: exhibit,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  ExhibitDetailScreen(exhibit: exhibit),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
