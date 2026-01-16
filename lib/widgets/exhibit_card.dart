import 'package:flutter/material.dart';
import 'package:viveka_anubhuti/models/exhibit.dart';

class ExhibitCard extends StatelessWidget {
  const ExhibitCard({
    super.key,
    required this.exhibit,
    required this.onTap,
  });

  final Exhibit exhibit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final preview = exhibit.description.length > 120
        ? '${exhibit.description.substring(0, 120)}...'
        : exhibit.description;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          child: const Icon(Icons.collections_bookmark),
        ),
        title: Text(
          exhibit.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(preview),
      ),
    );
  }
}
