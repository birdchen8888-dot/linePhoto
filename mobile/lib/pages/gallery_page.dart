import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/sticker_provider.dart';
import '../models/sticker.dart';

class GalleryPage extends StatefulWidget {
  const GalleryPage({super.key});

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  String _filter = 'ALL'; // ALL | UPLOAD | AI

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StickerProvider>().fetchAll();
    });
  }

  List<Sticker> _filtered(List<Sticker> all) {
    if (_filter == 'UPLOAD') return all.where((s) => !s.isAi).toList();
    if (_filter == 'AI')     return all.where((s) => s.isAi).toList();
    return all;
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<StickerProvider>();
    final list = _filtered(prov.stickers);

    return Scaffold(
      appBar: AppBar(
        title: const Text('我的貼圖庫'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: '製作新貼圖',
            onPressed: () => context.go('/editor'),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── 篩選 Chips ────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                _FilterChip(label: '全部',    value: 'ALL',    selected: _filter, onTap: (v) => setState(() => _filter = v)),
                const SizedBox(width: 8),
                _FilterChip(label: '📤 上傳', value: 'UPLOAD', selected: _filter, onTap: (v) => setState(() => _filter = v)),
                const SizedBox(width: 8),
                _FilterChip(label: '🤖 AI',  value: 'AI',     selected: _filter, onTap: (v) => setState(() => _filter = v)),
              ],
            ),
          ),

          // ── 內容 ──────────────────────────────
          Expanded(
            child: prov.loading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF06C755)))
                : prov.error != null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(prov.error!,
                                style: const TextStyle(color: Colors.red)),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: prov.fetchAll,
                              child: const Text('重試'),
                            ),
                          ],
                        ),
                      )
                    : list.isEmpty
                        ? _EmptyState(
                            onTap: () => context.go('/editor'))
                        : RefreshIndicator(
                            color: const Color(0xFF06C755),
                            onRefresh: prov.fetchAll,
                            child: GridView.builder(
                              padding: const EdgeInsets.all(12),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 370 / 380, // 圖 + 資訊列
                              ),
                              itemCount: list.length,
                              itemBuilder: (_, i) => _StickerCard(
                                sticker:  list[i],
                                fullUrl:  prov.fullUrl,
                                onEdit:   () {
                                  prov.setCurrent(list[i]);
                                  context.go('/editor?id=${list[i].id}');
                                },
                                onShare:  () => Share.share(
                                    '我用 LINE 貼圖產生器做了一張貼圖！\n${prov.fullUrl(list[i].displayUrl)}'),
                                onDelete: () => _confirmDelete(context, prov, list[i]),
                              ),
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext ctx, StickerProvider prov, Sticker s) async {
    final ok = await showDialog<bool>(
      context: ctx,
      builder: (_) => AlertDialog(
        title: const Text('確認刪除'),
        content: Text('確定要刪除「${s.name}」嗎？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(_, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(_, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('刪除'),
          ),
        ],
      ),
    );
    if (ok == true) await prov.deleteSticker(s.id);
  }
}

// ─────────────────────────────────────────────────
// 子元件
// ─────────────────────────────────────────────────

class _FilterChip extends StatelessWidget {
  final String label;
  final String value;
  final String selected;
  final ValueChanged<String> onTap;

  const _FilterChip({
    required this.label,
    required this.value,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = selected == value;
    return GestureDetector(
      onTap: () => onTap(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF06C755) : Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: isSelected ? const Color(0xFF06C755) : Colors.grey[200]!),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color:      isSelected ? Colors.white : Colors.grey[700],
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

class _StickerCard extends StatelessWidget {
  final Sticker sticker;
  final String Function(String) fullUrl;
  final VoidCallback onEdit;
  final VoidCallback onShare;
  final VoidCallback onDelete;

  const _StickerCard({
    required this.sticker,
    required this.fullUrl,
    required this.onEdit,
    required this.onShare,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 圖片
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                CachedNetworkImage(
                  imageUrl:   fullUrl(sticker.displayUrl),
                  fit:        BoxFit.contain,
                  placeholder: (_, __) => const Center(
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Color(0xFF06C755))),
                  errorWidget: (_, __, ___) =>
                      const Icon(Icons.broken_image, color: Colors.grey),
                ),
                // 來源 badge
                Positioned(
                  top: 6,
                  left: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: sticker.isAi
                          ? Colors.purple[100]
                          : Colors.blue[100],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      sticker.isAi ? '🤖 AI' : '📤',
                      style: TextStyle(
                        fontSize: 10,
                        color: sticker.isAi
                            ? Colors.purple[700]
                            : Colors.blue[700],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 資訊列
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 4, 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    sticker.name,
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w500),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                // 操作選單
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, size: 18),
                  padding: EdgeInsets.zero,
                  onSelected: (v) {
                    if (v == 'edit')   onEdit();
                    if (v == 'share')  onShare();
                    if (v == 'delete') onDelete();
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit',   child: Text('✏️ 編輯')),
                    PopupMenuItem(value: 'share',  child: Text('📤 分享')),
                    PopupMenuItem(value: 'delete', child: Text('🗑 刪除',
                        style: TextStyle(color: Colors.red))),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onTap;
  const _EmptyState({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🎨', style: TextStyle(fontSize: 60)),
          const SizedBox(height: 12),
          const Text('尚無貼圖，快去製作吧！',
              style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: onTap,
            child: const Text('開始製作'),
          ),
        ],
      ),
    );
  }
}
