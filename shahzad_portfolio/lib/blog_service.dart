import 'package:supabase_flutter/supabase_flutter.dart';
import 'blog_model.dart';

class BlogService {
  final SupabaseClient _client = Supabase.instance.client;
  static const String table = 'blogs';

  Future<List<Blog>> fetchBlogs() async {
    final resp = await _client
        .from(table)
        .select('id,title,category,excerpt,content,image_url,published_at,author,slug')
        .order('published_at', ascending: false);
    return (resp as List<dynamic>)
        .map((e) => Blog.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  Future<Blog?> createBlog(Blog blog) async {
    final resp = await _client
        .from(table)
        .insert(blog.toInsert())
        .select()
        .maybeSingle();
    if (resp == null) return null;
    return Blog.fromMap(resp);
  }

  Future<Blog?> updateBlog(int id, Blog blog) async {
    final resp = await _client
        .from(table)
        .update(blog.toInsert())
        .eq('id', id)
        .select()
        .maybeSingle();
    if (resp == null) return null;
    return Blog.fromMap(resp);
  }

  Future<void> deleteBlog(int id) async {
    await _client.from(table).delete().eq('id', id);
  }
}