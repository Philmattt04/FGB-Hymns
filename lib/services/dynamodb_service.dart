// lib/services/dynamodb_service.dart
import 'dart:convert';
import 'package:aws_dynamodb_api/dynamodb-2012-08-10.dart' as dynamodb;
import 'package:aws_common/aws_common.dart';

class DynamoDBService {
  final String region = 'us-east-1';
  final String tableName = 'fgb-hymns';
  
  late dynamodb.DynamoDB _dynamoDB;
  
  DynamoDBService() {
    // Initialize with default credentials from environment
    final credentials = AWSCredentials.fromEnvironment();
    final config = dynamodb.DynamoDBConfiguration(
      region: region,
      credentials: credentials,
    );
    _dynamoDB = dynamodb.DynamoDB(config);
  }
  
  // Method to query DynamoDB directly
  Future<List<Map<String, String>>> querySongsFromDynamoDB() async {
    try {
      print('Querying DynamoDB table: $tableName');
      
      final request = dynamodb.ScanInput(
        tableName: tableName,
        // Optional: Add filter expression if needed
        // filterExpression: 'status = :status',
        // expressionAttributeValues: {
        //   ':status': dynamodb.AttributeValue(s: 'ok')
        // },
      );
      
      final response = await _dynamoDB.scan(request);
      final items = response.items;
      
      if (items == null || items.isEmpty) {
        print('No items found in DynamoDB table');
        return [];
      }
      
      // Transform DynamoDB items to song format
      final List<Map<String, String>> songs = [];
      
      for (var item in items) {
        final hymnCode = item['hymn_code']?.s;
        final status = item['status']?.s;
        
        if (hymnCode != null && status == 'ok') {
          songs.add({
            'name': hymnCode,
            'url': 'https://fgb-hymn-audio.s3.us-east-1.amazonaws.com/$hymnCode.mp3',
          });
        }
      }
      
      print('Found ${songs.length} songs in DynamoDB');
      return songs;
      
    } catch (e) {
      print('Error querying DynamoDB: $e');
      rethrow;
    }
  }
  
  // Alternative: Query specific hymn codes
  Future<List<Map<String, String>>> querySpecificHymns(List<String> hymnCodes) async {
    try {
      final keys = hymnCodes.map((code) => {
        'hymn_code': dynamodb.AttributeValue(s: code)
      }).toList();
      
      final request = dynamodb.BatchGetItemInput(
        requestItems: {
          tableName: dynamodb.KeysAndAttributes(
            keys: keys,
          ),
        },
      );
      
      final response = await _dynamoDB.batchGetItem(request);
      final items = response.responses?[tableName];
      
      if (items == null || items.isEmpty) {
        return [];
      }
      
      return items.map((item) {
        final hymnCode = item['hymn_code']?.s ?? '';
        return {
          'name': hymnCode,
          'url': 'https://fgb-hymn-audio.s3.us-east-1.amazonaws.com/$hymnCode.mp3',
        };
      }).toList();
      
    } catch (e) {
      print('Error batch querying DynamoDB: $e');
      rethrow;
    }
  }
}