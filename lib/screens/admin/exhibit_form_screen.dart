import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:viveka_anubhuti/core/file_storage.dart';
import 'package:viveka_anubhuti/data/repositories/exhibit_repository.dart';
import 'package:viveka_anubhuti/models/exhibit.dart';

class ExhibitFormScreen extends StatefulWidget {
  const ExhibitFormScreen({super.key, this.exhibit});

  final Exhibit? exhibit;

  @override
  State<ExhibitFormScreen> createState() => _ExhibitFormScreenState();
}

class _ExhibitFormScreenState extends State<ExhibitFormScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final ExhibitRepository _repository = ExhibitRepository();
  final FileStorage _fileStorage = FileStorage();
  final ImagePicker _imagePicker = ImagePicker();

  String? _imagePath;
  String? _audioPath;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final exhibit = widget.exhibit;
    if (exhibit != null) {
      _titleController.text = exhibit.title;
      _descriptionController.text = exhibit.description;
      _imagePath = exhibit.imagePath;
      _audioPath = exhibit.audioPath;
    }
  }

  Future<void> _pickImage() async {
    final picked = await _imagePicker.pickImage(source: ImageSource.gallery);
    if (picked == null) {
      return;
    }
    final copiedPath = await _fileStorage.copyToAppStorage(File(picked.path));
    setState(() {
      _imagePath = copiedPath;
    });
  }

  Future<void> _pickAudio() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3', 'm4a', 'wav'],
    );
    if (result == null || result.files.single.path == null) {
      return;
    }
    final filePath = result.files.single.path!;
    final copiedPath = await _fileStorage.copyToAppStorage(File(filePath));
    setState(() {
      _audioPath = copiedPath;
    });
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    if (title.isEmpty || description.isEmpty) {
      setState(() {
        _errorMessage = 'Title and description are required.';
      });
      return;
    }

    final now = DateTime.now().toIso8601String();
    final exhibit = Exhibit(
      id: widget.exhibit?.id,
      title: title,
      description: description,
      imagePath: _imagePath,
      audioPath: _audioPath,
      createdAt: widget.exhibit?.createdAt ?? now,
    );

    if (widget.exhibit == null) {
      await _repository.addExhibit(exhibit);
    } else {
      await _repository.updateExhibit(exhibit);
    }

    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.exhibit != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Exhibit' : 'Add Exhibit')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descriptionController,
              maxLines: 6,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.photo),
                  label: const Text('Pick Photo'),
                ),
                const SizedBox(width: 12),
                if (_imagePath != null)
                  Expanded(
                    child: Text(
                      _imagePath!,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: _pickAudio,
                  icon: const Icon(Icons.audiotrack),
                  label: const Text('Pick Audio'),
                ),
                const SizedBox(width: 12),
                if (_audioPath != null)
                  Expanded(
                    child: Text(
                      _audioPath!,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (_errorMessage != null)
              Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.red),
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _save,
                    child: const Text('Save'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
