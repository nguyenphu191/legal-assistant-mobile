// lib/core/router/app_router.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../providers/auth_provider.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/chat/chat_screen.dart';
import '../../screens/chat/chat_history_screen.dart';
import '../../screens/documents/documents_screen.dart';
import '../../screens/documents/document_detail_screen.dart';

class AppRouter {
  // Route paths
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/';
  static const String chat = '/chat';
  static const String chatHistory = '/chat/history';
  static const String documents = '/documents';
  static const String documentDetail = '/documents/:id';

  static GoRouter createRouter(AuthProvider authProvider) {
    return GoRouter(
      initialLocation: authProvider.isLoggedIn ? home : login,

      // Redirect logic
      redirect: (context, state) {
        final isLoggedIn = authProvider.isLoggedIn;
        final isInitialized = authProvider.isInitialized;

        // Chờ auth provider initialize
        if (!isInitialized) {
          return splash;
        }

        final isLoginRoute = state.fullPath == login;
        final isRegisterRoute = state.fullPath == register;
        final isAuthRoute = isLoginRoute || isRegisterRoute;

        // Nếu chưa đăng nhập và không phải trang auth -> redirect to login
        if (!isLoggedIn && !isAuthRoute) {
          return login;
        }

        // Nếu đã đăng nhập và đang ở trang auth -> redirect to home
        if (isLoggedIn && isAuthRoute) {
          return home;
        }

        return null; // Không redirect
      },

      routes: [
        // Splash Screen
        GoRoute(
          path: splash,
          name: 'splash',
          builder: (context, state) => const SplashScreen(),
        ),

        // Auth Routes
        GoRoute(
          path: login,
          name: 'login',
          builder: (context, state) => const LoginScreen(),
        ),

        GoRoute(
          path: register,
          name: 'register',
          builder: (context, state) => const RegisterScreen(),
        ),

        // Main App Routes
        GoRoute(
          path: home,
          name: 'home',
          builder: (context, state) => const HomeScreen(),
        ),

        // Chat Routes
        GoRoute(
          path: chat,
          name: 'chat',
          builder: (context, state) {
            final conversationId = state.uri.queryParameters['conversationId'];
            return ChatScreen(conversationId: conversationId);
          },
        ),

        GoRoute(
          path: chatHistory,
          name: 'chatHistory',
          builder: (context, state) => const ChatHistoryScreen(),
        ),

        // Documents Routes
        GoRoute(
          path: documents,
          name: 'documents',
          builder: (context, state) {
            final query = state.uri.queryParameters['q'];
            final category = state.uri.queryParameters['category'];
            return DocumentsScreen(
              initialQuery: query,
              initialCategory: category,
            );
          },
        ),

        GoRoute(
          path: documentDetail,
          name: 'documentDetail',
          builder: (context, state) {
            final documentId = state.pathParameters['id']!;
            return DocumentDetailScreen(documentId: documentId);
          },
        ),
      ],

      // Error handling
      errorBuilder: (context, state) => ErrorScreen(error: state.error),
    );
  }
}

// Splash Screen
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primary,
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo
            Icon(
              Icons.gavel,
              size: 64,
              color: Colors.white,
            ),
            SizedBox(height: 24),
            Text(
              'Legal Assistant',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Trợ lý pháp luật AI',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white70,
              ),
            ),
            SizedBox(height: 32),
            CircularProgressIndicator(
              color: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}

// Error Screen
class ErrorScreen extends StatelessWidget {
  final Exception? error;

  const ErrorScreen({
    super.key,
    this.error,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lỗi'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 24),
              Text(
                'Có lỗi xảy ra',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              if (error != null) ...[
                Text(
                  error.toString(),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
              ],
              ElevatedButton(
                onPressed: () {
                  // Trở về trang chủ
                  context.go(AppRouter.home);
                },
                child: const Text('Về trang chủ'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Navigation helper methods
extension AppRouterExtension on BuildContext {
  // Auth navigation
  void goToLogin() => go(AppRouter.login);
  void goToRegister() => go(AppRouter.register);

  // Main navigation
  void goToHome() => go(AppRouter.home);
  void goToChat({String? conversationId}) {
    if (conversationId != null) {
      go('${AppRouter.chat}?conversationId=$conversationId');
    } else {
      go(AppRouter.chat);
    }
  }

  void goToChatHistory() => go(AppRouter.chatHistory);

  void goToDocuments({String? query, String? category}) {
    final params = <String, String>{};
    if (query != null) params['q'] = query;
    if (category != null) params['category'] = category;

    final uri = Uri(path: AppRouter.documents, queryParameters: params);
    go(uri.toString());
  }

  void goToDocumentDetail(String documentId) {
    go(AppRouter.documentDetail.replaceFirst(':id', documentId));
  }

  // Navigation with result
  Future<T?> pushToChat<T extends Object?>({String? conversationId}) {
    if (conversationId != null) {
      return push<T>('${AppRouter.chat}?conversationId=$conversationId');
    } else {
      return push<T>(AppRouter.chat);
    }
  }

  Future<T?> pushToDocumentDetail<T extends Object?>(String documentId) {
    return push<T>(AppRouter.documentDetail.replaceFirst(':id', documentId));
  }
}
