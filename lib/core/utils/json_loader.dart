import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class JsonLoader {
  /// Loads a JSON file from assets and returns it as a list of strings.
  /// Used for flat lists (spy locations, nhie prompts, etc.)
  static Future<List<String>> loadStringList(String assetPath) async {
    try {
      final String raw = await rootBundle.loadString(assetPath);
      final List<dynamic> decoded = json.decode(raw) as List<dynamic>;
      return decoded.map((e) => e.toString()).toList();
    } catch (e) {
      debugPrint('JsonLoader error loading $assetPath: $e');
      return [];
    }
  }

  /// Loads a JSON file and returns a list of maps.
  /// Used for Would You Rather where each item has optionA and optionB.
  static Future<List<Map<String, dynamic>>> loadMapList(String assetPath) async {
    try {
      final String raw = await rootBundle.loadString(assetPath);
      final List<dynamic> decoded = json.decode(raw) as List<dynamic>;
      return decoded.map((e) => e as Map<String, dynamic>).toList();
    } catch (e) {
      debugPrint('JsonLoader error loading $assetPath: $e');
      return [];
    }
  }
}
