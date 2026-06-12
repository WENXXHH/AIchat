import 'dart:developer' as developer;

class Logger {
  static void d(String message) {
    developer.log(message, name: 'DEBUG');
  }

  static void e(String message) {
    developer.log(message, name: 'ERROR', level: 1000);
  }

  static void i(String message) {
    developer.log(message, name: 'INFO');
  }

  static void w(String message) {
    developer.log(message, name: 'WARN', level: 900);
  }
}