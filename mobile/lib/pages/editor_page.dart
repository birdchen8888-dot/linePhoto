import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:share_plus/share_plus.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../providers/sticker_provider.dart';
import '../models/sticker.dart';
import '../widgets/text_overlay_sheet.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/frame_sheet.dart';

class EditorPage extends StatefulWidget {
  final int? stickerId;
  const EditorPage({super.key, this.stickerId});

  @override
  State<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends State<EditorPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final _picker = ImagePicker();

  // AI 表單
  final _promptCtrl = TextEditingController();
  String _aiStyle    = 'cute cartoon sticker';
  int    _aiCount    = 1;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    if (widget.stickerId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<StickerProvider>().fetchAll();
      });
    }
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _promptCtrl.dispose();
    super.dispose();
  }

  // ─── 選取圖片 ─────────────────────────────────
  Future<void> _pickImage(ImageSource source) async {
    final xFile = await _picker.pickImage(source: source, imageQuality: 90);
    if (xFile == null || !mounted) return;
    final prov = context.read<StickerProvider>();
    final result = await prov.uploadImage(File(xFile.path));
    if (result != null && mounted) {
      Fluttertoast.showToast(msg: '上傳成功！');
    }
  }

  // ─── AI 生成 ──────────────────────────────────
  Future<void> _generateAi() async {
    if (_promptCtrl.text.trim().isEmpty) return;
    final prov    = context.read<StickerProvider>();
    final results = await prov.generateAi(
      prompt: _promptCtrl.text.trim(),
      style:  _aiStyle,
      count:  _aiCount,
    );
    if (results.isNotEmpty && mounted) {
      Fluttertoast.showToast(msg: '生成 ${results.length} 張貼圖！');
      setState(() {});
    }
  }

  // ─── 分享 ────────────────────────────────────
  Future<void> _share(String url) async {
    await Share.share('我用 LINE 貼圖產生器做了一張貼圖！\n$url');
  }

  // ─── 後製按鈕列 ──────────────────────────────
  Widget _buildEditTools(StickerProvider prov) {
    final id = prov.current!.id;
    return Column(
      children: [
        // 後製 action chips
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _ActionChip(
              icon: '✏️',
              label: '加文字',
              onTap: () => showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (_) => TextOverlaySheet(
                  stickerId: id,
                  onApply: (params) async {
                    Navigator.pop(context);
                    await prov.addText(
                      stickerId: id,
                      text:        params['text'],
                      fontSize:    params['fontSize'],
                      color:       params['color'],
                      strokeColor: params['strokeColor'],
                      x:           params['x'],
                      y:           params['y'],
                      align:       params['align'],
                      bold:        params['bold'],
                    );
                  },
                ),
              ),
            ),
            _ActionChip(
              icon: '🎨',
              label: '濾鏡',
              onTap: () => showModalBottomSheet(
                context: context,
                builder: (_) => FilterSheet(
                  stickerId: id,
                  onApply: (filterType, intensity) async {
                    Navigator.pop(context);
                    await prov.applyFilter(id, filterType, intensity);
                  },
                ),
              ),
            ),
            _ActionChip(
              icon: '🖼',
              label: '邊框',
              onTap: () => showModalBottomSheet(
                context: context,
                builder: (_) => FrameSheet(
                  stickerId: id,
                  onApply: (color, width, style) async {
                    Navigator.pop(context);
                    await prov.addFrame(id, color, width, style);
                  },
                ),
              ),
            ),
            _ActionChip(
              icon: '✂️',
              label: '去背',
              onTap: () async {
                await prov.removeBg(id);
                Fluttertoast.showToast(msg: '背景已移除');
              },
            ),
            _ActionChip(
              icon: '📐',
              label: 'LINE規格',
              onTap: () async {
                await prov.resize(id);
                Fluttertoast.showToast(msg: '已調整至 370×320');
              },
            ),
            _ActionChip(
              icon: '🔄',
              label: '還原',
              onTap: () async {
                await prov.reset(id);
                Fluttertoast.showToast(msg: '已還原至原始圖片');
              },
            ),
          ],
        ),
        const SizedBox(height: 16),
        // 分享按鈕
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _share(prov.fullUrl(prov.current!.displayUrl)),
            icon: const Icon(Icons.share),
            label: const Text('分享貼圖'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF06C755),
              side: const BorderSide(color: Color(0xFF06C755)),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<StickerProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('貼圖編輯器'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.photo_library_outlined),
            onPressed: () => context.go('/gallery'),
          ),
        ],
        bottom: TabBar(
          controller: _tabCtrl,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(icon: Icon(Icons.upload_file), text: '上傳圖片'),
            Tab(icon: Icon(Icons.auto_awesome), text: 'AI 生成'),
          ],
        ),
      ),
      body: Column(
        children: [
          // ── 預覽區 ────────────────────────────
          Container(
            color: Colors.grey[100],
            width: double.infinity,
            height: 200,
            child: prov.loading
                ? const Center(
                    child: CircularProgressIndicator(
                        color: Color(0xFF06C755)))
                : prov.current != null
                    ? CachedNetworkImage(
                        imageUrl: prov.fullUrl(prov.current!.displayUrl),
                        key: ValueKey(prov.current!.displayUrl),
                        fit: BoxFit.contain,
                        placeholder: (_, __) => const Center(
                            child: CircularProgressIndicator(
                                color: Color(0xFF06C755))),
                        errorWidget: (_, __, ___) =>
                            const Icon(Icons.broken_image, size: 48, color: Colors.grey),
                      )
                    : const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.image_outlined, size: 48, color: Colors.grey),
                            SizedBox(height: 8),
                            Text('尚未選取圖片',
                                style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                      ),
          ),

          if (prov.error != null)
            Container(
              color: Colors.red[50],
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(prov.error!,
                  style: const TextStyle(color: Colors.red, fontSize: 12)),
            ),

          // ── Tab 內容 ──────────────────────────
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                // ─── Tab 1：上傳 ──────────────
                SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => _pickImage(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library),
                        label: const Text('從相簿選取'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () => _pickImage(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt),
                        label: const Text('拍照'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF06C755),
                          side: const BorderSide(color: Color(0xFF06C755)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                      if (prov.current != null) ...[
                        const Divider(height: 32),
                        const Text('後製工具',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 15)),
                        const SizedBox(height: 12),
                        _buildEditTools(prov),
                      ],
                    ],
                  ),
                ),

                // ─── Tab 2：AI 生成 ───────────
                SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Prompt
                      const Text('描述你的貼圖',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 15)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _promptCtrl,
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText: '例如：一隻戴眼鏡的貓咪，開心地揮手',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: Color(0xFF06C755)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // 風格
                      const Text('風格',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: _aiStyle,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                        ),
                        items: const [
                          DropdownMenuItem(
                              value: 'cute cartoon sticker', child: Text('可愛卡通')),
                          DropdownMenuItem(
                              value: 'anime sticker', child: Text('日系動漫')),
                          DropdownMenuItem(
                              value: 'pixel art sticker', child: Text('像素風格')),
                          DropdownMenuItem(
                              value: 'watercolor sticker', child: Text('水彩風格')),
                          DropdownMenuItem(
                              value: 'chibi style sticker', child: Text('Q 版人物')),
                        ],
                        onChanged: (v) => setState(() => _aiStyle = v!),
                      ),
                      const SizedBox(height: 16),

                      // 數量
                      Row(
                        children: [
                          const Text('產生數量',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 14)),
                          const Spacer(),
                          _CounterButton(
                            value: _aiCount,
                            min: 1,
                            max: 4,
                            onChanged: (v) => setState(() => _aiCount = v),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // 生成按鈕
                      ElevatedButton.icon(
                        onPressed: prov.loading ? null : _generateAi,
                        icon: prov.loading
                            ? const SizedBox(
                                width: 18, height: 18,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white))
                            : const Icon(Icons.auto_awesome),
                        label: Text(prov.loading ? '生成中...' : '開始生成'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),

                      if (prov.current != null) ...[
                        const Divider(height: 32),
                        const Text('後製工具',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 15)),
                        const SizedBox(height: 12),
                        _buildEditTools(prov),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────
// 小元件
// ─────────────────────────────────────────────────

class _ActionChip extends StatelessWidget {
  final String icon;
  final String label;
  final VoidCallback onTap;

  const _ActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(icon, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 4),
            Text(label, style: const TextStyle(fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

class _CounterButton extends StatelessWidget {
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  const _CounterButton({
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: value > min ? () => onChanged(value - 1) : null,
          icon: const Icon(Icons.remove_circle_outline),
          color: const Color(0xFF06C755),
        ),
        Text('$value', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        IconButton(
          onPressed: value < max ? () => onChanged(value + 1) : null,
          icon: const Icon(Icons.add_circle_outline),
          color: const Color(0xFF06C755),
        ),
      ],
    );
  }
}
