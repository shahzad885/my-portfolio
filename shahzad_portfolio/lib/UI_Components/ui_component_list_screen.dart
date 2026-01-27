import 'package:flutter/material.dart';
import 'ui_component_model.dart';
import 'ui_component_service.dart';
import 'ui_component_form_screen.dart';

class UIComponentListScreen extends StatefulWidget {
  const UIComponentListScreen({super.key});

  @override
  State<UIComponentListScreen> createState() => _UIComponentListScreenState();
}

class _UIComponentListScreenState extends State<UIComponentListScreen> {
  final _service = UIComponentService();
  late Future<List<UIComponent>> _future;

  @override
  void initState() {
    super.initState();
    _future = _service.fetchComponents();
  }

  Future<void> _refresh() async {
    setState(() {
      _future = _service.fetchComponents();
    });
  }

  Future<void> _create() async {
    final changed = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const UIComponentFormScreen()),
    );
    if (changed == true) _refresh();
  }

  Future<void> _edit(UIComponent component) async {
    final changed = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => UIComponentFormScreen(existing: component)),
    );
    if (changed == true) _refresh();
  }

  Future<void> _delete(UIComponent component) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Component'),
        content: Text('Are you sure you want to delete "${component.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      try {
        await _service.deleteComponent(component.id!);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Component deleted successfully')),
          );
        }
        _refresh();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Delete failed: $e')),
        );
      }
    }
  }

  Widget _buildComponentCard(UIComponent component) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      child: InkWell(
        onTap: () => _edit(component),
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            if (component.imageUrl != null)
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                child: Image.network(
                  component.imageUrl!,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 180,
                      color: Colors.grey[300],
                      child: const Icon(Icons.broken_image, size: 64, color: Colors.grey),
                    );
                  },
                ),
              )
            else
              Container(
                height: 180,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                ),
                child: Center(
                  child: Icon(Icons.widgets, size: 64, color: Colors.grey[400]),
                ),
              ),
            
            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title and menu
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          component.title,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ),
                      PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'edit') {
                            _edit(component);
                          } else if (value == 'delete') {
                            _delete(component);
                          }
                        },
                        itemBuilder: (ctx) => [
                          const PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(Icons.edit, size: 20),
                                SizedBox(width: 8),
                                Text('Edit'),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(Icons.delete, size: 20, color: Colors.red),
                                SizedBox(width: 8),
                                Text('Delete', style: TextStyle(color: Colors.red)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  
                  // Description
                  Text(
                    component.description,
                    style: Theme.of(context).textTheme.bodyMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),
                  
                  // Tech Stacks
                  if (component.techStacks.isNotEmpty)
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: component.techStacks.map((tech) {
                        return Chip(
                          label: Text(
                            tech,
                            style: const TextStyle(fontSize: 12),
                          ),
                          backgroundColor: Colors.blue[50],
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        );
                      }).toList(),
                    ),
                  
                  // URLs
                  if (component.demoUrl != null || component.sourceCodeUrl != null) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        if (component.demoUrl != null)
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                // Handle demo URL tap
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Demo: ${component.demoUrl}')),
                                );
                              },
                              icon: const Icon(Icons.visibility, size: 16),
                              label: const Text('Demo', style: TextStyle(fontSize: 12)),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                              ),
                            ),
                          ),
                        if (component.demoUrl != null && component.sourceCodeUrl != null)
                          const SizedBox(width: 8),
                        if (component.sourceCodeUrl != null)
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                // Handle source code URL tap
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Code: ${component.sourceCodeUrl}')),
                                );
                              },
                              icon: const Icon(Icons.code, size: 16),
                              label: const Text('Code', style: TextStyle(fontSize: 12)),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(List<UIComponent> components) {
    if (components.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.widgets_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No UI components yet',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap + to add your first component',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.builder(
        itemCount: components.length,
        itemBuilder: (context, index) {
          return _buildComponentCard(components[index]);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('UI Components'),
        actions: [
          IconButton(
            onPressed: _create,
            icon: const Icon(Icons.add),
            tooltip: 'Add Component',
          ),
        ],
      ),
      body: FutureBuilder<List<UIComponent>>(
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
                  Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                  const SizedBox(height: 16),
                  Text('Error: ${snapshot.error}'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _refresh,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          return _buildList(snapshot.data ?? []);
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _create,
        tooltip: 'Add Component',
        child: const Icon(Icons.add),
      ),
    );
  }
}
