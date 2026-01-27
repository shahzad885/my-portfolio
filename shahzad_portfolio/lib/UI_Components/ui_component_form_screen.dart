import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'ui_component_model.dart';
import 'ui_component_service.dart';

class UIComponentFormScreen extends StatefulWidget {
  final UIComponent? existing;
  const UIComponentFormScreen({super.key, this.existing});

  @override
  State<UIComponentFormScreen> createState() => _UIComponentFormScreenState();
}

class _UIComponentFormScreenState extends State<UIComponentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  final _demoUrlCtrl = TextEditingController();
  final _sourceCodeUrlCtrl = TextEditingController();
  final _techStacksCtrl = TextEditingController();
  bool _saving = false;
  final _service = UIComponentService();
  final _picker = ImagePicker();
  File? _pickedImageFile;
  String? _existingImageUrl;
  final _supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    final component = widget.existing;
    if (component != null) {
      _titleCtrl.text = component.title;
      _descriptionCtrl.text = component.description;
      _demoUrlCtrl.text = component.demoUrl ?? '';
      _sourceCodeUrlCtrl.text = component.sourceCodeUrl ?? '';
      _techStacksCtrl.text = component.techStacks.join(', ');
      _existingImageUrl = component.imageUrl;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descriptionCtrl.dispose();
    _demoUrlCtrl.dispose();
    _sourceCodeUrlCtrl.dispose();
    _techStacksCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 1600);
    if (picked != null) {
      setState(() {
        _pickedImageFile = File(picked.path);
      });
    }
  }

  Future<String?> _uploadImageIfNeeded() async {
    if (_pickedImageFile == null) {
      return _existingImageUrl; // Keep previous if unchanged
    }
    final fileName = '${DateTime.now().millisecondsSinceEpoch}_${_pickedImageFile!.path.split('/').last}';
    const bucket = 'component-images';
    try {
      final storage = _supabase.storage.from(bucket);
      // Upload
      await storage.upload(
        fileName,
        _pickedImageFile!,
        fileOptions: const FileOptions(
          cacheControl: '3600',
          upsert: false,
        ),
      );
      // Retrieve public URL using the fileName
      final publicUrl = storage.getPublicUrl(fileName);
      return publicUrl;
    } catch (e) {
      rethrow;
    }
  }

  List<String> _parseTechStacks(String input) {
    return input
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    String? imageUrl;
    try {
      imageUrl = await _uploadImageIfNeeded();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Image upload failed: $e')),
      );
      setState(() => _saving = false);
      return;
    }

    final techStacks = _parseTechStacks(_techStacksCtrl.text);
    
    final component = UIComponent(
      id: widget.existing?.id,
      title: _titleCtrl.text.trim(),
      description: _descriptionCtrl.text.trim(),
      imageUrl: imageUrl,
      demoUrl: _demoUrlCtrl.text.trim().isEmpty ? null : _demoUrlCtrl.text.trim(),
      sourceCodeUrl: _sourceCodeUrlCtrl.text.trim().isEmpty ? null : _sourceCodeUrlCtrl.text.trim(),
      techStacks: techStacks,
    );

    try {
      if (component.id == null) {
        await _service.createComponent(component);
      } else {
        await _service.updateComponent(component.id!, component);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Save failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'New UI Component' : 'Edit UI Component'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  hintText: 'e.g., Animated Login Button',
                ),
                validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionCtrl,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Describe the UI component',
                ),
                maxLines: 4,
                validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Component Preview Image', style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        ElevatedButton.icon(
                          onPressed: _saving ? null : _pickImage,
                          icon: const Icon(Icons.image),
                          label: const Text('Select Image'),
                        ),
                        if (_pickedImageFile != null)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(left: 12),
                              child: Text(
                                _pickedImageFile!.path.split('/').last,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (_pickedImageFile != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          _pickedImageFile!,
                          height: 200,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      )
                    else if (_existingImageUrl != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          _existingImageUrl!,
                          height: 200,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      )
                    else
                      const Text('No image selected.'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _demoUrlCtrl,
                decoration: const InputDecoration(
                  labelText: 'Demo URL (optional)',
                  hintText: 'https://demo.example.com',
                  prefixIcon: Icon(Icons.link),
                ),
                keyboardType: TextInputType.url,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _sourceCodeUrlCtrl,
                decoration: const InputDecoration(
                  labelText: 'Source Code URL (optional)',
                  hintText: 'https://github.com/username/repo',
                  prefixIcon: Icon(Icons.code),
                ),
                keyboardType: TextInputType.url,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _techStacksCtrl,
                decoration: const InputDecoration(
                  labelText: 'Tech Stacks',
                  hintText: 'React, TypeScript, Tailwind CSS',
                  helperText: 'Separate multiple tech stacks with commas',
                  prefixIcon: Icon(Icons.layers),
                ),
                validator: (v) => v == null || v.trim().isEmpty ? 'Add at least one tech stack' : null,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: const Icon(Icons.save),
                  label: Text(_saving ? 'Saving...' : 'Save Component'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
