import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'blog_model.dart';
import 'blog_service.dart';

class BlogFormScreen extends StatefulWidget {
  final Blog? existing;
  const BlogFormScreen({super.key, this.existing});

  @override
  State<BlogFormScreen> createState() => _BlogFormScreenState();
}

class _BlogFormScreenState extends State<BlogFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();
  final _excerptCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  final _slugCtrl = TextEditingController();
  bool _saving = false;
  final _service = BlogService();
  final _picker = ImagePicker();
  File? _pickedImageFile;
  String? _existingImageUrl;
  final _supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    final b = widget.existing;
    if (b != null) {
      _titleCtrl.text = b.title;
      _categoryCtrl.text = b.category;
      _excerptCtrl.text = b.excerpt;
      _contentCtrl.text = b.content ?? '';
      _existingImageUrl = b.imageUrl;
      _slugCtrl.text = b.slug ?? '';
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _categoryCtrl.dispose();
    _excerptCtrl.dispose();
    _contentCtrl.dispose();
    _slugCtrl.dispose();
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
    const bucket = 'blog-images';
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
      // Retrieve public URL using the fileName, not the upload result
      final publicUrl = storage.getPublicUrl(fileName);
      return publicUrl;
    } catch (e) {
      rethrow;
    }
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
    final blog = Blog(
      id: widget.existing?.id,
      title: _titleCtrl.text.trim(),
      category: _categoryCtrl.text.trim().isEmpty ? 'General' : _categoryCtrl.text.trim(),
      excerpt: _excerptCtrl.text.trim(),
      content: _contentCtrl.text.trim().isEmpty ? null : _contentCtrl.text.trim(),
      imageUrl: imageUrl,
      slug: _slugCtrl.text.trim().isEmpty ? null : _slugCtrl.text.trim(),
    );
    try {
      if (blog.id == null) {
        await _service.createBlog(blog);
      } else {
        await _service.updateBlog(blog.id!, blog);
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
        title: Text(widget.existing == null ? 'New Blog Post' : 'Edit Blog Post'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              TextFormField(
                controller: _categoryCtrl,
                decoration: const InputDecoration(labelText: 'Category'),
              ),
              TextFormField(
                controller: _excerptCtrl,
                decoration: const InputDecoration(labelText: 'Excerpt'),
                maxLines: 3,
                validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              TextFormField(
                controller: _contentCtrl,
                decoration: const InputDecoration(labelText: 'Full Content (optional, Markdown or plain text)'),
                maxLines: 6,
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    Text('Featured Image', style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        ElevatedButton.icon(
                          onPressed: _saving ? null : _pickImage,
                          icon: const Icon(Icons.image),
                          label: const Text('Select Image'),
                        ),
                        if (_pickedImageFile != null)
                          Padding(
                            padding: const EdgeInsets.only(left: 12),
                            child: Text(_pickedImageFile!.path.split('/').last, overflow: TextOverflow.ellipsis),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (_pickedImageFile != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          _pickedImageFile!,
                          height: 160,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      )
                    else if (_existingImageUrl != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          _existingImageUrl!,
                          height: 160,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      )
                    else
                      const Text('No image selected.'),
                  ],
                ),
              ),
              TextFormField(
                controller: _slugCtrl,
                decoration: const InputDecoration(labelText: 'Slug (optional, unique)'),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: const Icon(Icons.save),
                  label: Text(_saving ? 'Saving...' : 'Save Blog'),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}