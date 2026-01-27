class UIComponent {
  final int? id;
  final String title;
  final String description;
  final String? imageUrl;
  final String? demoUrl;
  final String? sourceCodeUrl;
  final List<String> techStacks;
  final DateTime? createdAt;

  UIComponent({
    this.id,
    required this.title,
    required this.description,
    this.imageUrl,
    this.demoUrl,
    this.sourceCodeUrl,
    required this.techStacks,
    this.createdAt,
  });

  factory UIComponent.fromMap(Map<String, dynamic> map) {
    return UIComponent(
      id: map['id'] as int?,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      imageUrl: map['image_url'],
      demoUrl: map['demo_url'],
      sourceCodeUrl: map['source_code_url'],
      techStacks: map['tech_stacks'] != null
          ? List<String>.from(map['tech_stacks'] as List)
          : [],
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'])
          : null,
    );
  }

  Map<String, dynamic> toInsert() {
    return {
      'title': title,
      'description': description,
      'image_url': imageUrl,
      'demo_url': demoUrl,
      'source_code_url': sourceCodeUrl,
      'tech_stacks': techStacks,
      // created_at default handled in DB
    }..removeWhere((key, value) => value == null);
  }
}
