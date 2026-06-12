import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'core/theme/light_theme.dart';
import 'core/theme/dark_theme.dart';
import 'pages/chat/chat_page.dart';
import 'providers/session_provider.dart';
import 'providers/chat_provider.dart';
import 'providers/theme_provider.dart';
import 'core/network/dio_client.dart';
import 'core/network/deepseek_api.dart';
import 'services/chat_service.dart';
import 'services/storage_service.dart';

void main() async {
  await dotenv.load();

  final storageService = StorageService();
  await storageService.init();
  await storageService.registerAdapters();
  await storageService.openBoxes();

  runApp(MyApp(storageService: storageService));
}

class MyApp extends StatelessWidget {
  final StorageService storageService;

  const MyApp({super.key, required this.storageService});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<StorageService>(create: (_) => storageService),
        Provider<DioClient>(create: (_) => DioClient()),
        Provider<DeepSeekApi>(
          create: (context) => DeepSeekApi(context.read<DioClient>()),
        ),
        Provider<ChatService>(
          create: (context) => ChatService(context.read<DeepSeekApi>()),
        ),
        ChangeNotifierProvider(
          create: (_) => SessionProvider(storageService: storageService),
        ),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'AI Chat',
            debugShowCheckedModeBanner: false,
            theme: lightTheme,
            darkTheme: darkTheme,
            themeMode: themeProvider.themeMode,
            home: const ChatPage(),
          );
        },
      ),
    );
  }
}
