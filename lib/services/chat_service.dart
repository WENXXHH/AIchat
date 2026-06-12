import 'dart:async';
import '../models/chat_message.dart';
import '../core/network/deepseek_api.dart';
import '../core/utils/logger.dart';

class ChatService {
  final DeepSeekApi _deepSeekApi;

  static const int _maxRetries = 3;
  static const int _initialDelayMs = 1000;
  static const int _maxDelayMs = 3000;

  ChatService([DeepSeekApi? deepSeekApi])
    : _deepSeekApi = deepSeekApi ?? DeepSeekApi();

  Future<String> sendMessage(String text, List<ChatMessage> history) async {
    final messages = List<ChatMessage>.from(history);
    messages.add(
      ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        content: text,
        role: MessageRole.user,
      ),
    );

    int retryCount = 0;
    Exception? lastException;

    while (retryCount < _maxRetries) {
      try {
        Logger.d('ChatService.sendMessage - 发送请求, 重试次数: $retryCount');
        final response = await _deepSeekApi.chat(messages, stream: false);
        Logger.d('ChatService.sendMessage - 请求成功');
        return response;
      } catch (e) {
        lastException = e is Exception ? e : Exception('Unknown error: $e');
        Logger.e(
          'ChatService.sendMessage - 请求失败 (重试$retryCount): ${lastException.toString()}',
        );

        if (_shouldRetry(lastException)) {
          retryCount++;
          if (retryCount < _maxRetries) {
            final delay = _getDelayMs(retryCount);
            Logger.d('ChatService.sendMessage - 等待 ${delay}ms 后重试');
            await Future.delayed(Duration(milliseconds: delay));
            continue;
          }
        }
        Logger.e('ChatService.sendMessage - 达到最大重试次数，抛出错误');
        rethrow;
      }
    }

    throw lastException ?? Exception('Unknown error');
  }

  Stream<String> sendMessageStream(
    String text,
    List<ChatMessage> history,
  ) async* {
    final messages = List<ChatMessage>.from(history);
    messages.add(
      ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        content: text,
        role: MessageRole.user,
      ),
    );

    int retryCount = 0;
    Exception? lastException;

    while (retryCount < _maxRetries) {
      try {
        Logger.d('ChatService.sendMessageStream - 发送流式请求, 重试次数: $retryCount');
        await for (final chunk in _deepSeekApi.chatStream(messages)) {
          yield chunk;
        }
        Logger.d('ChatService.sendMessageStream - 流式请求完成');
        return;
      } catch (e) {
        lastException = e is Exception ? e : Exception('Unknown error: $e');
        Logger.e(
          'ChatService.sendMessageStream - 流式请求失败 (重试$retryCount): ${lastException.toString()}',
        );

        if (_shouldRetry(lastException)) {
          retryCount++;
          if (retryCount < _maxRetries) {
            final delay = _getDelayMs(retryCount);
            Logger.d('ChatService.sendMessageStream - 等待 ${delay}ms 后重试');
            await Future.delayed(Duration(milliseconds: delay));
            continue;
          }
        }
        Logger.e('ChatService.sendMessageStream - 达到最大重试次数，抛出错误');
        rethrow;
      }
    }

    throw lastException ?? Exception('Unknown error');
  }

  bool _shouldRetry(Exception error) {
    final errorMessage = error.toString().toLowerCase();
    return errorMessage.contains('timeout') ||
        errorMessage.contains('连接超时') ||
        errorMessage.contains('网络连接') ||
        errorMessage.contains('服务器内部错误') ||
        errorMessage.contains('500') ||
        errorMessage.contains('502') ||
        errorMessage.contains('503') ||
        errorMessage.contains('socketexception');
  }

  int _getDelayMs(int retryCount) {
    final delay = _initialDelayMs * (retryCount * retryCount);
    return delay > _maxDelayMs ? _maxDelayMs : delay;
  }
}
