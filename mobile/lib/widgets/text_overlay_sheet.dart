import 'package:flutter/material.dart';

class TextOverlaySheet extends StatefulWidget {
  final int stickerId;
  final void Function(Map<String, dynamic> params) onApply;

  const TextOverlaySheet({
    super.key,
    required this.stickerId,
    required this.onApply,
  });

  @override
  State<TextOverlaySheet> createState() => _TextOverlaySheetState();
}

class _TextOverlaySheetState extends State<TextOverlaySheet> {
  final _textCtrl = TextEditingController();
  int    _fontSize    = 36;
  Color  _color       = Colors.white;
  Color  _strokeColor = Colors.black;
  double _x           = 50;
  double _y           = 85;
  String _align       = 'CENTER';
  bool   _bold        = false;

  String _colorToHex(Color c) =>
      '#${c.red.toRadixString(16).padLeft(2, '0')}${c.green.toRadixString(16).padLeft(2, '0')}${c.blue.toRadixString(16).padLeft(2, '0')}'.toUpperCase();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('✏️ 加文字',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),

            // 文字輸入
            TextField(
              controller: _textCtrl,
              decoration: InputDecoration(
                labelText: '輸入文字',
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF06C755)),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // 字型大小
            Row(
              children: [
                const Text('字型大小', style: TextStyle(fontSize: 13)),
                Expanded(
                  child: Slider(
                    value: _fontSize.toDouble(),
                    min: 12,
                    max: 100,
                    divisions: 88,
                    activeColor: const Color(0xFF06C755),
                    onChanged: (v) => setState(() => _fontSize = v.toInt()),
                  ),
                ),
                Text('$_fontSize', style: const TextStyle(fontSize: 13)),
              ],
            ),

            // 文字顏色
            Row(
              children: [
                const Text('文字顏色', style: TextStyle(fontSize: 13)),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () => _pickColor(
                    context, _color, (c) => setState(() => _color = c)),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: _color,
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                const Text('描邊顏色', style: TextStyle(fontSize: 13)),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () => _pickColor(
                    context, _strokeColor,
                    (c) => setState(() => _strokeColor = c)),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: _strokeColor,
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // X Y 位置
            Row(
              children: [
                const Text('X ', style: TextStyle(fontSize: 13)),
                Expanded(
                  child: Slider(
                    value: _x,
                    min: 0,
                    max: 100,
                    activeColor: const Color(0xFF06C755),
                    onChanged: (v) => setState(() => _x = v),
                  ),
                ),
                Text('${_x.toInt()}%', style: const TextStyle(fontSize: 12)),
              ],
            ),
            Row(
              children: [
                const Text('Y ', style: TextStyle(fontSize: 13)),
                Expanded(
                  child: Slider(
                    value: _y,
                    min: 5,
                    max: 100,
                    activeColor: const Color(0xFF06C755),
                    onChanged: (v) => setState(() => _y = v),
                  ),
                ),
                Text('${_y.toInt()}%', style: const TextStyle(fontSize: 12)),
              ],
            ),

            // 對齊 + 粗體
            Row(
              children: [
                const Text('對齊', style: TextStyle(fontSize: 13)),
                const SizedBox(width: 8),
                for (final a in ['LEFT', 'CENTER', 'RIGHT'])
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(a == 'LEFT' ? '靠左' : a == 'CENTER' ? '置中' : '靠右'),
                      selected: _align == a,
                      selectedColor: const Color(0xFF06C755),
                      labelStyle: TextStyle(
                        color: _align == a ? Colors.white : null,
                        fontSize: 12,
                      ),
                      onSelected: (_) => setState(() => _align = a),
                    ),
                  ),
                const Spacer(),
                const Text('粗體', style: TextStyle(fontSize: 13)),
                Switch(
                  value: _bold,
                  activeColor: const Color(0xFF06C755),
                  onChanged: (v) => setState(() => _bold = v),
                ),
              ],
            ),
            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: _textCtrl.text.trim().isEmpty
                  ? null
                  : () => widget.onApply({
                        'text':        _textCtrl.text.trim(),
                        'fontSize':    _fontSize,
                        'color':       _colorToHex(_color),
                        'strokeColor': _colorToHex(_strokeColor),
                        'x':           _x,
                        'y':           _y,
                        'align':       _align,
                        'bold':        _bold,
                      }),
              style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14)),
              child: const Text('套用文字'),
            ),
          ],
        ),
      ),
    );
  }

  void _pickColor(
      BuildContext ctx, Color initial, ValueChanged<Color> onPick) async {
    Color temp = initial;
    await showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        title: const Text('選擇顏色'),
        content: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Colors.white, Colors.black, Colors.red, Colors.orange,
            Colors.yellow, Colors.green, Colors.blue, Colors.purple,
            Colors.pink, Colors.teal, Colors.brown, Colors.grey,
          ].map((c) => GestureDetector(
                onTap: () {
                  temp = c;
                  Navigator.pop(_);
                },
                child: Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    color: c,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                ),
              )).toList(),
        ),
      ),
    );
    onPick(temp);
  }
}
