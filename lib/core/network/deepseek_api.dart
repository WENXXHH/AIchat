import 'dart:convert';
import 'package:dio/dio.dart';
import 'dio_client.dart';
import '../constants/api_constants.dart';
import '../../models/chat_message.dart';

/// DeepSeek API 封装类 - 处理与 DeepSeek 模型的通信
class DeepSeekApi {
  final DioClient _dioClient;

  DeepSeekApi([DioClient? dioClient]) : _dioClient = dioClient ?? DioClient();

  /// 发送聊天请求（支持流式和非流式）
  /// [messages] - 消息历史列表
  /// [stream] - 是否启用流式响应
  Future<String> chat(List<ChatMessage> messages, {bool stream = false}) async {
    final requestData = {
      'model': ApiConstants.model,
      'messages': messages
          .map(
            (msg) => {
              'role': msg.role == MessageRole.user ? 'user' : 'assistant',
              'content': msg.content,
            },
          )
          .toList(),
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

      // 非流式直接返回完整响应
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

  /// 发送流式聊天请求（SSE格式）
  /// [messages] - 消息历史列表
  /// 返回字符流，逐块返回AI响应
  Stream<String> chatStream(List<ChatMessage> messages) async* {
    final requestData = {
      'model': ApiConstants.model,
      'messages': messages
          .map(
            (msg) => {
              'role': msg.role == MessageRole.user ? 'user' : 'assistant',
              'content': msg.content,
            },
          )
          .toList(),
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
        // 按行解析 SSE 格式
        while (buffer.contains('\n')) {
          final newlineIndex = buffer.indexOf('\n');
          final line = buffer.substring(0, newlineIndex);
          buffer = buffer.substring(newlineIndex + 1);

          // 解析 data: 前缀的 SSE 消息
          if (line.startsWith('data: ')) {
            final jsonString = line.substring(6).trim();
            if (jsonString.isEmpty) continue;
            if (jsonString == '[DONE]') {
              return; // 流结束标志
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
              continue; // 忽略解析错误
            }
          }
        }
      }
    } catch (e) {
      throw Exception('Stream request failed: $e');
    }
  }
}
