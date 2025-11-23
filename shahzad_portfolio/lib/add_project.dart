import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddProjectScreen extends StatefulWidget {
  const AddProjectScreen({super.key});

  @override
  State<AddProjectScreen> createState() => _AddProjectScreenState();
}

class _AddProjectScreenState extends State<AddProjectScreen> {
  final titleController = TextEditingController();
  final descController = TextEditingController();
  final urlController = TextEditingController();

  final List<String> linkTypes = [
    'GitHub','GitLab','Bitbucket','Website','Video','Figma','Docs','Demo'
  ];
  String selectedLinkType = 'Website';

  final List<String> categories = ['AI(DL/ML)', 'Mobile apps', 'Web development', 'UI/UX'];
  String selectedCategory = 'Web development';

  final List<String> allStacks = [
    'Flutter','Dart','Firebase','Supabase','Node.js','Express','Next.js','React','Angular','Vue','Python','FastAPI','PostgreSQL','MongoDB','Redis'
  ];
  final Set<String> selectedStacks = {};

  File? selectedImage;
  final picker = ImagePicker();
  final supabase = Supabase.instance.client;
  bool isPicking = false;
  bool isSubmitting = false;

  Future<void> pickImage() async {
    if (isPicking) return; // guard against re-entry
    setState(() => isPicking = true);
    try {
      final file = await picker.pickImage(source: ImageSource.gallery);
      if (file != null) {
        setState(() => selectedImage = File(file.path));
      }
    } on PlatformException catch (e) {
      if (e.code == 'already_active') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Image picker already active')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Image pick failed: ${e.code}')),
        );
      }
    } finally {
      if (mounted) setState(() => isPicking = false);
    }
  }

  Future<String> uploadImage(File file) async {
    final fileName = "project_${DateTime.now().millisecondsSinceEpoch}.jpg";
    final user = supabase.auth.currentUser;
    if (user == null) throw Exception('User must be authenticated');
    
    // Use user-specific path or public path based on your RLS policy
    final storagePath = 'public/$fileName';
    final bucket = supabase.storage.from('my-projects');
    
    // Upload with explicit options
    await bucket.upload(
      storagePath,
      file,
      fileOptions: const FileOptions(
        cacheControl: '3600',
        upsert: false,
      ),
    );
    
    return bucket.getPublicUrl(storagePath);
  }

  Future<void> addProject() async {
    if (isSubmitting) return;
    if (selectedImage == null ||
        titleController.text.isEmpty ||
        descController.text.isEmpty ||
        urlController.text.isEmpty ||
        selectedStacks.isEmpty ||
        selectedCategory.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please complete all fields & choose stack")),
      );
      return;
    }
    // Ensure user is authenticated (RLS requires) – adjust as needed
    final user = supabase.auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in before adding a project.')),
      );
      return;
    }
    setState(() => isSubmitting = true);
    try {
      final imageUrl = await uploadImage(selectedImage!);
      final payload = {
        "title": titleController.text,
        "description": descController.text,
        "project_url": urlController.text,
        "image_url": imageUrl,
        "user_id": user.id,
        "link_type": selectedLinkType, // requires column link_type (text)
        "stack": selectedStacks.toList(), // requires column stack (text[] or json)
        "category": selectedCategory, // requires column category (text)
      };
      await supabase.from("projects").insert(payload).select();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Project added successfully!'), backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      }
    } on StorageException catch (e) {
      final raw = e.message;
      final msg = raw.toLowerCase().contains('row')
          ? 'Upload blocked by RLS policy. Ensure path starts with public/ and policy allows this bucket.'
          : raw;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg)),
      );
    } on PostgrestException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('DB error: ${e.message}')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unexpected error: $e')),
      );
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add New Project")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Picker
            GestureDetector(
              onTap: pickImage,
              child: Container(
                height: 180,
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  color: Colors.grey.shade200,
                ),
                child: selectedImage == null
                    ? const Center(child: Text("Tap to upload image"))
                    : Image.file(selectedImage!, fit: BoxFit.cover),
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: "Project Title"),
            ),
            const SizedBox(height: 10),

            TextField(
              controller: descController,
              decoration: const InputDecoration(labelText: "Description"),
              maxLines: 3,
            ),
            const SizedBox(height: 10),

            TextField(
              controller: urlController,
              decoration: const InputDecoration(labelText: "Project URL"),
            ),

            const SizedBox(height: 20),
            Text("Category", style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: selectedCategory,
              decoration: InputDecoration(
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: categories.map((cat) => DropdownMenuItem(
                value: cat,
                child: Text(cat),
              )).toList(),
              onChanged: (val) => setState(() => selectedCategory = val!),
            ),

            const SizedBox(height: 20),
            Text("Link Type", style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: linkTypes.map((t) {
                final sel = t == selectedLinkType;
                return ChoiceChip(
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_iconForLinkType(t), size: 18),
                      const SizedBox(width: 4),
                      Text(t),
                    ],
                  ),
                  selected: sel,
                  onSelected: (_) => setState(() => selectedLinkType = t),
                );
              }).toList(),
            ),

            const SizedBox(height: 24),
            Text("Tech Stack", style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: allStacks.map((s) {
                final active = selectedStacks.contains(s);
                return FilterChip(
                  label: Text(s),
                  selected: active,
                  onSelected: (val) {
                    setState(() {
                      if (val) { selectedStacks.add(s); } else { selectedStacks.remove(s); }
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: isSubmitting ? null : addProject,
              child: Text(isSubmitting ? "Submitting..." : "Add Project"),
            )
          ],
        ),
      ),
    );
  }
  IconData _iconForLinkType(String t) {
    switch (t) {
      case 'GitHub': return Icons.code;
      case 'GitLab': return Icons.construction;
      case 'Bitbucket': return Icons.storage;
      case 'Website': return Icons.language;
      case 'Video': return Icons.play_circle_outline;
      case 'Figma': return Icons.palette_outlined;
      case 'Docs': return Icons.description_outlined;
      case 'Demo': return Icons.rocket_launch_outlined;
      default: return Icons.link;
    }
  }
}
