import 'package:supabase_flutter/supabase_flutter.dart';
import 'ui_component_model.dart';

class UIComponentService {
  final SupabaseClient _client = Supabase.instance.client;
  static const String table = 'ui_components';

  Future<List<UIComponent>> fetchComponents() async {
    final resp = await _client
        .from(table)
        .select('id,title,description,image_url,demo_url,source_code_url,tech_stacks,created_at')
        .order('created_at', ascending: false);
    return (resp as List<dynamic>)
        .map((e) => UIComponent.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  Future<UIComponent?> createComponent(UIComponent component) async {
    final resp = await _client
        .from(table)
        .insert(component.toInsert())
        .select()
        .maybeSingle();
    if (resp == null) return null;
    return UIComponent.fromMap(resp);
  }

  Future<UIComponent?> updateComponent(int id, UIComponent component) async {
    final resp = await _client
        .from(table)
        .update(component.toInsert())
        .eq('id', id)
        .select()
        .maybeSingle();
    if (resp == null) return null;
    return UIComponent.fromMap(resp);
  }

  Future<void> deleteComponent(int id) async {
    await _client.from(table).delete().eq('id', id);
  }
}
