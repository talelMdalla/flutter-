import 'package:flutter/material.dart';
import 'utils/colors.dart';
import 'models/user_model.dart'; // ✅ Fix : Import pour UserModel
import 'screens/login_screen.dart';
import 'package:flutter/foundation.dart' show kIsWeb; // Pour détection web
import 'screens/home_screen.dart';
import 'screens/chat_screen.dart'; // Import pour chat

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Khedma.tn',
      theme: ThemeData(
        primarySwatch: Colors.green,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        useMaterial3: true,
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/home': (context) {
          final user = ModalRoute.of(context)!.settings.arguments as UserModel;
          return HomeScreen(user: user);
        },
        '/chat': (context) {
          final args = ModalRoute.of(context)!.settings.arguments
              as Map<String, dynamic>?;
          return ChatScreen(
            currentUserId:
                args?['currentUserId'] ?? '19', // ✅ Fix : currentUserId
            otherUserId: args?['otherUserId'] ?? '',
            otherUserName: args?['otherUserName'] ?? '',
            otherProfileImage:
                args?['otherProfileImage'] ?? '', // ✅ Fix : otherProfileImage
          );
        },
      },
      debugShowCheckedModeBanner: false,
    );
  }
}
