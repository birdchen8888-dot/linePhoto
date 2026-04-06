import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('LINE 貼圖產生器'),
        actions: [
          IconButton(
            icon: const Icon(Icons.photo_library_outlined),
            tooltip: '我的貼圖庫',
            onPressed: () => context.go('/gallery'),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              // 標題
              const Text(
                '🎨 製作你的專屬 LINE 貼圖',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'LINE 貼圖規格：370 × 320 px',
                style: TextStyle(fontSize: 13, color: Colors.grey[500]),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),

              // 上傳卡片
              _FeatureCard(
                icon: '📤',
                title: '上傳手機相片',
                subtitle: '從相簿選擇或拍照，\n自動裁切成 LINE 規格',
                color: const Color(0xFFE8F5E9),
                onTap: () => context.go('/editor'),
              ),
              const SizedBox(height: 16),

              // AI 生成卡片
              _FeatureCard(
                icon: '🤖',
                title: 'AI 生成貼圖',
                subtitle: '輸入文字描述，\n讓 AI 自動生成可愛貼圖',
                color: const Color(0xFFEDE7F6),
                onTap: () => context.go('/editor?mode=ai'),
              ),
              const SizedBox(height: 32),

              // 後製功能 chip 列
              const Text('✨ 後製功能',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: const [
                  _FeatureChip('✏️ 加文字'),
                  _FeatureChip('🖼 加邊框'),
                  _FeatureChip('🎨 濾鏡效果'),
                  _FeatureChip('✂️ 背景移除'),
                  _FeatureChip('📐 LINE 規格'),
                ],
              ),

              const Spacer(),

              // 前往圖庫
              OutlinedButton.icon(
                onPressed: () => context.go('/gallery'),
                icon: const Icon(Icons.photo_library),
                label: const Text('查看我的貼圖庫'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: const BorderSide(color: Color(0xFF06C755)),
                  foregroundColor: const Color(0xFF06C755),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 40)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(subtitle,
                      style:
                          TextStyle(fontSize: 13, color: Colors.grey[600])),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  final String label;
  const _FeatureChip(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Text(label, style: const TextStyle(fontSize: 13)),
    );
  }
}
