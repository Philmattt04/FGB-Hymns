// lib/services/hymn_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class Hymn {
  final String hymnCode;
  final String title;
  final String lyrics;
  final String audioPath;

  Hymn({
    required this.hymnCode,
    required this.title,
    required this.lyrics,
    required this.audioPath,
  });

  factory Hymn.fromJson(Map<String, dynamic> json) {
    return Hymn(
      hymnCode: json['hymn_code']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      lyrics: json['lyrics']?.toString() ?? '',
      audioPath: json['audio_path']?.toString() ?? '',
    );
  }
}

// Make sure fetchSongs is defined here
Future<List<Hymn>> fetchSongs() async {
  try {
    final response = await http.get(
      Uri.parse('https://c9kk3s080b.execute-api.us-east-1.amazonaws.com/prod/hymns'),
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
      final itemsJson = jsonResponse['items'] as List<dynamic>? ?? [];
      
      return itemsJson.map((itemJson) => Hymn.fromJson(itemJson)).toList();
    } else {
      throw Exception('HTTP ${response.statusCode}: ${response.body}');
    }
  } catch (e) {
    print('Error fetching hymns: $e');
    rethrow;
  }
}