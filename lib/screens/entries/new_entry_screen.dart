import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/journal_entry.dart';
import '../../services/firestore_service.dart';
import '../../services/storage_service.dart';

class NewEntryScreen extends StatefulWidget {
  final int initialMood;
  final JournalEntry? existingEntry;

  const NewEntryScreen({
    super.key,
    this.initialMood = 3,
    this.existingEntry,
  });

  @override
  State<NewEntryScreen> createState() => _NewEntryScreenState();
}

class _NewEntryScreenState extends State<NewEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _textController = TextEditingController();
  final FirestoreService _firestore = FirestoreService();
  final StorageService _storage = StorageService();
  final ImagePicker _picker = ImagePicker();

  static const List<String> _availableTags = [
    'sleep',
    'school',
    'gym',
    'friends',
    'work',
    'family',
  ];

  late int _mood;
  late Set<String> _selectedTags;
  File? _pickedImage;
  String? _existingPhotoUrl;
  double _uploadProgress = 0;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingEntry;
    _mood = existing?.mood ?? widget.initialMood;
    _selectedTags = {...(existing?.tags ?? <String>[])};
    _textController.text = existing?.text ?? '';
    _existingPhotoUrl = existing?.photoUrl;
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (file != null) {
      setState(() => _pickedImage = File(file.path));
    }
  }

  Future<void> _saveEntry() async {
    if (!_formKey.currentState!.validate()) return;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    setState(() {
      _isSaving = true;
      _uploadProgress = 0;
    });

    try {
      String? photoUrl = _existingPhotoUrl;
      if (_pickedImage != null) {
        photoUrl = await _storage.uploadEntryPhoto(
          uid: uid,
          file: _pickedImage!,
          onProgress: (p) => setState(() => _uploadProgress = p),
        );
      }

      if (widget.existingEntry != null) {
        await _firestore.updateEntry(
          uid: uid,
          entryId: widget.existingEntry!.id,
          text: _textController.text.trim(),
          mood: _mood,
          tags: _selectedTags.toList(),
          photoUrl: photoUrl,
        );
      } else {
        await _firestore.addEntry(
          uid: uid,
          text: _textController.text.trim(),
          mood: _mood,
          tags: _selectedTags.toList(),
          photoUrl: photoUrl,
        );
      }

      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save entry: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingEntry != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Entry' : 'New Entry')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _textController,
              maxLines: 6,
              decoration: const InputDecoration(
                labelText: 'What is on your mind?',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Entry cannot be empty.';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            Text('Mood: $_mood / 5', style: Theme.of(context).textTheme.titleMedium),
            Slider(
              value: _mood.toDouble(),
              min: 1,
              max: 5,
              divisions: 4,
              label: '$_mood',
              onChanged: (val) => setState(() => _mood = val.round()),
            ),
            const SizedBox(height: 12),
            Text('Tags', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _availableTags.map((tag) {
                final selected = _selectedTags.contains(tag);
                return FilterChip(
                  label: Text(tag),
                  selected: selected,
                  onSelected: (val) {
                    setState(() {
                      if (val) {
                        _selectedTags.add(tag);
                      } else {
                        _selectedTags.remove(tag);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: _isSaving ? null : _pickPhoto,
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(_pickedImage != null || _existingPhotoUrl != null
                  ? 'Change Photo'
                  : 'Add Optional Photo'),
            ),
            if (_pickedImage != null) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(_pickedImage!, height: 180, fit: BoxFit.cover),
              ),
            ] else if (_existingPhotoUrl != null) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(_existingPhotoUrl!, height: 180, fit: BoxFit.cover),
              ),
            ],
            if (_isSaving && _uploadProgress > 0 && _uploadProgress < 1) ...[
              const SizedBox(height: 12),
              LinearProgressIndicator(value: _uploadProgress),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _isSaving ? null : _saveEntry,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: _isSaving
                    ? const CircularProgressIndicator(strokeWidth: 2)
                    : Text(isEditing ? 'Update Entry' : 'Save Entry'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
