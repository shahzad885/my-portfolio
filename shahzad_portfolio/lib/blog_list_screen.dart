import 'package:flutter/material.dart';
import 'blog_model.dart';
import 'blog_service.dart';
import 'blog_form_screen.dart';

class BlogListScreen extends StatefulWidget {
  const BlogListScreen({super.key});

  @override
  State<BlogListScreen> createState() => _BlogListScreenState();
}

class _BlogListScreenState extends State<BlogListScreen> {
  final _service = BlogService();
  late Future<List<Blog>> _future;

  @override
  void initState() {
    super.initState();
    _future = _service.fetchBlogs();
  }

  Future<void> _refresh() async {
    setState(() {
      _future = _service.fetchBlogs();
    });
  }

  Future<void> _create() async {
    final changed = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const BlogFormScreen()),
    );
    if (changed == true) _refresh();
  }

  Future<void> _edit(Blog blog) async {
    final changed = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => BlogFormScreen(existing: blog)),
    );
    if (changed == true) _refresh();
  }

  Future<void> _delete(Blog blog) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Blog'),
        content: Text('Are you sure you want to delete "${blog.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirm == true) {
      try {
        await _service.deleteBlog(blog.id!);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Deleted')),);
        }
        _refresh();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Delete failed: $e')),
        );
      }
    }
  }

  Widget _buildList(List<Blog> blogs) {
    if (blogs.isEmpty) {
      return const Center(child: Text('No blog posts yet'));
    }
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.separated(
        itemCount: blogs.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final b = blogs[index];
          return ListTile(
            title: Text(b.title),
            subtitle: Text(b.excerpt),
            trailing: PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') {
                  _edit(b);
                } else if (value == 'delete') {
                  _delete(b);
                }
              },
              itemBuilder: (ctx) => [
                const PopupMenuItem(value: 'edit', child: Text('Edit')),
                const PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
            onTap: () => _edit(b),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Blogs'),
        actions: [
          IconButton(onPressed: _create, icon: const Icon(Icons.add)),
        ],
      ),
      body: FutureBuilder<List<Blog>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Error: ${snapshot.error}'),
                  const SizedBox(height: 12),
                  ElevatedButton(onPressed: _refresh, child: const Text('Retry')),
                ],
              ),
            );
          }
          return _buildList(snapshot.data ?? []);
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _create,
        child: const Icon(Icons.add),
      ),
    );
  }
}