import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/aviso.dart';

class StorageService {
  static const String _key = 'avisos_guardados';

  Future<List<Aviso>> obtenerGuardados() async {
    final prefs = await SharedPreferences.getInstance();
    final lista = prefs.getStringList(_key) ?? [];
    return lista
        .map((e) => Aviso.fromJson(jsonDecode(e) as Map<String, dynamic>))
        .toList();
  }

  Future<void> guardar(Aviso aviso) async {
    final prefs = await SharedPreferences.getInstance();
    final lista = prefs.getStringList(_key) ?? [];
    final yaExiste = lista.any((e) {
      final m = jsonDecode(e) as Map<String, dynamic>;
      return m['id'] == aviso.id;
    });
    if (!yaExiste) {
      lista.add(jsonEncode(aviso.toJson()));
      await prefs.setStringList(_key, lista);
    }
  }

  Future<void> quitar(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final lista = prefs.getStringList(_key) ?? [];
    lista.removeWhere((e) {
      final m = jsonDecode(e) as Map<String, dynamic>;
      return m['id'] == id;
    });
    await prefs.setStringList(_key, lista);
  }
}
