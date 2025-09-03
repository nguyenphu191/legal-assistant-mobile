// lib/main.dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:logger/logger.dart';

import 'app.dart';
import 'providers/auth_provider.dart';
import 'providers/chat_provider.dart';
import 'providers/documents_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final logger = Logger();

  try {
    // Initialize Firebase
    await Firebase.initializeApp();
    logger.i('Firebase initialized successfully');

    runApp(
      MultiProvider(
        providers: [
          // Authentication Provider
          ChangeNotifierProvider(
            create: (_) => AuthProvider(),
          ),

          // Chat Provider
          ChangeNotifierProvider(
            create: (_) => ChatProvider(),
          ),

          // Documents Provider
          ChangeNotifierProvider(
            create: (_) => DocumentsProvider(),
          ),
        ],
        child: const LegalAssistantApp(),
      ),
    );
  } catch (e) {
    logger.e('App initialization failed: $e');

    // Run app with error state
    runApp(
      MaterialApp(
        title: 'Legal Assistant',
        home: Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Colors.red,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Lỗi khởi tạo ứng dụng',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  e.toString(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    // Restart app
                    main();
                  },
                  child: const Text('Thử lại'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
