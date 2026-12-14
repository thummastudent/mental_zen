import 'dart:typed_data';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/journal_entry.dart';
import '../../services/firestore_service.dart';
import '../../services/storage_service.dart';
import '../../theme/app_theme.dart';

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
  Uint8List? _pickedImageBytes;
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
      final bytes = await file.readAsBytes();
      if (mounted) {
        setState(() => _pickedImageBytes = bytes);
      }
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
      if (_pickedImageBytes != null) {
        photoUrl = await _storage.uploadEntryPhoto(
          uid: uid,
          bytes: _pickedImageBytes!,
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
        ).timeout(const Duration(seconds: 3), onTimeout: () {});
      } else {
        await _firestore.addEntry(
          uid: uid,
          text: _textController.text.trim(),
          mood: _mood,
          tags: _selectedTags.toList(),
          photoUrl: photoUrl,
        ).timeout(const Duration(seconds: 3), onTimeout: () {});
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
                hintText: 'Write about your day...',
                alignLabelWithHint: true,
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Entry cannot be empty.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: AppTheme.wireframeBox(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Mood slider 1 to 5 ($_mood)',
                      style: Theme.of(context).textTheme.bodyMedium),
                  Slider(
                    value: _mood.toDouble(),
                    min: 1,
                    max: 5,
                    divisions: 4,
                    activeColor: AppTheme.primaryBlue,
                    label: '$_mood',
                    onChanged: (val) => setState(() => _mood = val.round()),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: AppTheme.wireframeBox(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Tags:', style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: _availableTags.map((tag) {
                      final selected = _selectedTags.contains(tag);
                      return FilterChip(
                        label: Text(tag),
                        selected: selected,
                        selectedColor:
                            AppTheme.primaryBlue.withValues(alpha: 0.2),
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
                ],
              ),
            ),
            const SizedBox(height: 12),
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: _isSaving ? null : _pickPhoto,
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: AppTheme.wireframeBox(context),
                child: Text(
                  _pickedImageBytes != null || _existingPhotoUrl != null
                      ? 'Change photo'
                      : '+ Add photo',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ),
            if (_pickedImageBytes != null) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.memory(_pickedImageBytes!,
                    height: 180, fit: BoxFit.cover),
              ),
            ] else if (_existingPhotoUrl != null) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(_existingPhotoUrl!,
                    height: 180, fit: BoxFit.cover),
              ),
            ],
            if (_isSaving && _uploadProgress > 0 && _uploadProgress < 1) ...[
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: _uploadProgress,
                color: AppTheme.primaryBlue,
              ),
            ],
            const SizedBox(height: 18),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton(
                onPressed: _isSaving ? null : _saveEntry,
                child: _isSaving
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(isEditing ? 'Update' : 'Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
