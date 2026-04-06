import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import 'pages/home_page.dart';
import 'pages/editor_page.dart';
import 'pages/gallery_page.dart';
import 'providers/sticker_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => StickerProvider()),
      ],
      child: const LinePhotoApp(),
    ),
  );
}

final _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/',        builder: (_, __) => const HomePage()),
    GoRoute(path: '/editor',  builder: (_, state) {
      final id = state.uri.queryParameters['id'];
      return EditorPage(stickerId: id != null ? int.tryParse(id) : null);
    }),
    GoRoute(path: '/gallery', builder: (_, __) => const GalleryPage()),
  ],
);

class LinePhotoApp extends StatelessWidget {
  const LinePhotoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'LINE 貼圖產生器',
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF06C755), // LINE 綠
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF06C755),
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF06C755),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }
}
