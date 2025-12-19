import 'dart:convert';
import 'package:http/http.dart' as http;

class AwsService {
  // ✅ Replace with your actual API Gateway URL
  final String apiBaseUrl = 'https://YOUR_API_ID.execute-api.REGION.amazonaws.com/dev';
  
  Future<List<Map<String, dynamic>>> fetchAllHymns() async {
    try {
      print('🌐 Calling API: $apiBaseUrl/hymns');
      
      final response = await http.get(
        Uri.parse('$apiBaseUrl/hymns'),
        headers: {'Content-Type': 'application/json'},
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        // Handle array response: [{...}, {...}]
        if (data is List) {
          return data.cast<Map<String, dynamic>>();
        }
        
        // Handle object response: {"hymns": [...], "success": true}
        if (data is Map) {
          final List<dynamic> hymnsList = data['hymns'] ?? data['data'] ?? data['items'] ?? [];
          return hymnsList.cast<Map<String, dynamic>>();
        }
        
        return [];
      } else {
        throw Exception('Failed to load hymns: ${response.statusCode}');
      }
    } catch (e) {
      print('Error: $e');
      rethrow;
    }
  }
}