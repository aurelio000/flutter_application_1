// lib/services/storage.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class Storage {
  static const String _keyCatatan = 'daftar_catatan';
  static const String _keyArsip = 'daftar_arsip';

  Future<List<Map<String, dynamic>>> getCatatanList() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> jsonList = prefs.getStringList(_keyCatatan) ?? [];
    return jsonList.map((jsonString) => jsonDecode(jsonString) as Map<String, dynamic>).toList();
  }

  Future<void> saveCatatanList(List<Map<String, dynamic>> list) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> jsonList = list.map((json) => jsonEncode(json)).toList();
    await prefs.setStringList(_keyCatatan, jsonList);
  }

  Future<List<Map<String, dynamic>>> getArsipList() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> jsonList = prefs.getStringList(_keyArsip) ?? [];
    return jsonList.map((jsonString) => jsonDecode(jsonString) as Map<String, dynamic>).toList();
  }

  Future<void> saveArsipList(List<Map<String, dynamic>> list) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> jsonList = list.map((json) => jsonEncode(json)).toList();
    await prefs.setStringList(_keyArsip, jsonList);
  }
}