import 'dart:convert';

import 'package:flutter/services.dart';

class LocalJson {
  static Future<dynamic> read(String path) async {
    try {
      String data = await rootBundle.loadString(path);

      dynamic json = jsonDecode(data);

      return json;
    } catch (e) {
      throw Exception('Failed to load JSON: $path - $e');
    }
  }

  static Future<List<dynamic>> readList(String path) async {
    try {
      dynamic data = await read(path);

      if (data is List) {
        return data;
      } else {
        throw Exception('');
      }
    } catch (e) {
      throw Exception('Failed to load JSON: $path - $e');
    }
  }

  static Future<Map<String, dynamic>> readObject(String path) async {
    try {
      dynamic data = await read(path);

      if (data is Map<String, dynamic>) {
        return data;
      } else {
        throw Exception('');
      }
    } catch (e) {
      throw Exception('Failed to load JSON: $path - $e');
    }
  }
}
