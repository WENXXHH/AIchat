import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'core/theme/light_theme.dart';
import 'core/theme/dark_theme.dart';
import 'pages/chat/chat_page.dart';
import 'providers/session_provider.dart';
import 'providers/chat_provider.dart';
import 'core/network/dio_client.dart';
import 'core/network/deepseek_api.dart';
import 'services/chat_service.dart';

void main() async {
  await dotenv.load();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<DioClient>(create: (_) => DioClient()),
        Provider<DeepSeekApi>(create: (context) => DeepSeekApi(context.read<DioClient>())),
        Provider<ChatService>(create: (context) => ChatService(context.read<DeepSeekApi>())),
        ChangeNotifierProvider(
          create: (_) => SessionProvider()..createSession('新会话'),
        ),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
      ],
      child: MaterialApp(
        title: 'DeepSeek Chat',
        debugShowCheckedModeBanner: false,
        theme: lightTheme,
        darkTheme: darkTheme,
        themeMode: ThemeMode.system,
        home: const ChatPage(),
      ),
    );
  }
}
