import 'dart:convert';
import 'package:dio/dio.dart';
import 'dio_client.dart';
import '../constants/api_constants.dart';
import '../../models/chat_message.dart';

class DeepSeekApi {
  final DioClient _dioClient;
  
  DeepSeekApi([DioClient? dioClient]) : _dioClient = dioClient ?? DioClient();
  
  Future<String> chat(List<ChatMessage> messages, {bool stream = false}) async {
    final requestData = {
      'model': ApiConstants.model,
      'messages': messages.map((msg) => {
        'role': msg.role == MessageRole.user ? 'user' : 'assistant',
        'content': msg.content,
      }).toList(),
      'stream': stream,
    };
    
    try {
      final response = await _dioClient.post(
        ApiConstants.chatEndpoint,
        data: requestData,
        options: Options(
          responseType: stream ? ResponseType.stream : ResponseType.json,
        ),
      );
      
      if (!stream) {
        final Map<String, dynamic> responseData = response.data;
        final choices = responseData['choices'] as List;
        if (choices.isNotEmpty) {
          final message = choices[0]['message'] as Map<String, dynamic>;
          return message['content'] as String;
        }
        throw Exception('No response from API');
      }
      
      return '';
    } catch (e) {
      throw Exception('API request failed: $e');
    }
  }
  
  Stream<String> chatStream(List<ChatMessage> messages) async* {
    final requestData = {
      'model': ApiConstants.model,
      'messages': messages.map((msg) => {
        'role': msg.role == MessageRole.user ? 'user' : 'assistant',
        'content': msg.content,
      }).toList(),
      'stream': true,
    };
    
    try {
      final response = await _dioClient.post(
        ApiConstants.chatEndpoint,
        data: requestData,
        options: Options(responseType: ResponseType.stream),
      );
      
      final stream = response.data.stream;
      final decoder = const Utf8Decoder();
      
      String buffer = '';
      await for (final chunk in stream) {
        buffer += decoder.convert(chunk);
        while (buffer.contains('\n')) {
          final newlineIndex = buffer.indexOf('\n');
          final line = buffer.substring(0, newlineIndex);
          buffer = buffer.substring(newlineIndex + 1);
          
          if (line.startsWith('data: ')) {
            final jsonString = line.substring(6).trim();
            if (jsonString.isEmpty) continue;
            if (jsonString == '[DONE]') {
              return;
            }
            try {
              final Map<String, dynamic> data = jsonDecode(jsonString);
              final choices = data['choices'] as List?;
              if (choices != null && choices.isNotEmpty) {
                final delta = choices[0]['delta'] as Map<String, dynamic>?;
                if (delta != null && delta.containsKey('content')) {
                  final content = delta['content'] as String;
                  if (content.isNotEmpty) {
                    yield content;
                  }
                }
              }
            } catch (e) {
              continue;
            }
          }
        }
      }
    } catch (e) {
      throw Exception('Stream request failed: $e');
    }
  }
}
