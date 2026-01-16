import 'dart:io';

import 'package:flutter/material.dart';
import 'package:viveka_anubhuti/models/exhibit.dart';
import 'package:viveka_anubhuti/widgets/audio_player_widget.dart';

class ExhibitDetailScreen extends StatelessWidget {
  const ExhibitDetailScreen({super.key, required this.exhibit});

  final Exhibit exhibit;

  @override
  Widget build(BuildContext context) {
    final imageFile =
        exhibit.imagePath != null ? File(exhibit.imagePath!) : null;

    return Scaffold(
      appBar: AppBar(title: Text(exhibit.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (imageFile != null && imageFile.existsSync())
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.file(imageFile, fit: BoxFit.cover),
              )
            else
              Container(
                height: 180,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Center(
                  child: Icon(Icons.image_not_supported, size: 48),
                ),
              ),
            const SizedBox(height: 16),
            Text(
              exhibit.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Text(
              exhibit.description,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            Text(
              'Audio Guide',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (exhibit.audioPath != null && exhibit.audioPath!.isNotEmpty)
              AudioPlayerWidget(audioPath: exhibit.audioPath!)
            else
              const Text('Audio not added yet'),
          ],
        ),
      ),
    );
  }
}
