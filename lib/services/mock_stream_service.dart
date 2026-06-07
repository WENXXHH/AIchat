import 'dart:async';


class MockStreamService {
  final Duration charDelay;

  MockStreamService({this.charDelay = const Duration(milliseconds: 80)});

  String _getResponse(String userMessage) {
    final lowerMessage = userMessage.toLowerCase();
    
    if (lowerMessage.contains('你好') || lowerMessage.contains('hello')) {
      return '你好，我是AI助手，很高兴认识你！有什么我可以帮助你的吗？';
    } else if (lowerMessage.contains('flutter')) {
      return 'Flutter是Google推出的跨平台UI框架，可以用一套代码同时开发iOS、Android、Web和桌面应用。它使用Dart语言，具有热重载、丰富的组件库和优秀的性能表现。';
    } else if (lowerMessage.contains('dart')) {
      return 'Dart是Google开发的客户端优化编程语言，专为多平台开发设计。它具有强类型、面向对象、JIT和AOT编译等特性，语法类似Java和JavaScript。';
    } else if (lowerMessage.contains('帮助') || lowerMessage.contains('help')) {
      return '我可以帮助你：\n\n1. 回答编程问题\n2. 解释技术概念\n3. 提供代码示例\n4. 进行日常对话\n\n请告诉我你想了解什么？';
    } else if (lowerMessage.contains('谢谢') || lowerMessage.contains('感谢')) {
      return '不客气！如果还有其他问题，随时可以问我。😊';
    } else {
      return '我收到了你的消息："$userMessage"\n\n这是一个模拟的AI回复。在Day 5-6，我们将接入真实的DeepSeek API，届时你会收到真实的AI回复。';
    }
  }

  Stream<String> generateStream(String userMessage) async* {
    final response = _getResponse(userMessage);
    
    for (int i = 0; i < response.length; i++) {
      await Future.delayed(charDelay);
      yield response[i];
    }
  }

  Future<String> generateComplete(String userMessage) async {
    final response = _getResponse(userMessage);
    await Future.delayed(const Duration(milliseconds: 100));
    return response;
  }
}
