import 'package:flutter/material.dart';

class FrameSheet extends StatefulWidget {
  final int stickerId;
  final void Function(String color, int width, String style) onApply;

  const FrameSheet({
    super.key,
    required this.stickerId,
    required this.onApply,
  });

  @override
  State<FrameSheet> createState() => _FrameSheetState();
}

class _FrameSheetState extends State<FrameSheet> {
  Color  _color = Colors.white;
  int    _width = 10;
  String _style = 'SOLID';

  static const _presetColors = [
    Colors.white, Colors.black, Colors.red, Colors.orange,
    Colors.yellow, Colors.green, Colors.blue, Colors.purple,
    Colors.pink,  Colors.teal,
  ];

  String _colorToHex(Color c) =>
      '#${c.red.toRadixString(16).padLeft(2, '0')}${c.green.toRadixString(16).padLeft(2, '0')}${c.blue.toRadixString(16).padLeft(2, '0')}'.toUpperCase();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('🖼 加邊框',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),

          // 邊框顏色
          const Text('邊框顏色', style: TextStyle(fontSize: 13)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _presetColors.map((c) {
              final isSelected = _color == c;
              return GestureDetector(
                onTap: () => setState(() => _color = c),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color:  c,
                    shape:  BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF06C755)
                          : Colors.grey[300]!,
                      width: isSelected ? 3 : 1,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),

          // 邊框寬度
          Row(
            children: [
              const Text('邊框寬度', style: TextStyle(fontSize: 13)),
              Expanded(
                child: Slider(
                  value:      _width.toDouble(),
                  min:        2,
                  max:        40,
                  divisions:  38,
                  activeColor: const Color(0xFF06C755),
                  onChanged:  (v) => setState(() => _width = v.toInt()),
                ),
              ),
              Text('$_width px', style: const TextStyle(fontSize: 13)),
            ],
          ),
          const SizedBox(height: 8),

          // 邊框樣式
          const Text('邊框樣式', style: TextStyle(fontSize: 13)),
          const SizedBox(height: 8),
          Row(
            children: ['SOLID', 'ROUNDED', 'SHADOW'].map((s) {
              final labels = {'SOLID': '實線', 'ROUNDED': '圓角', 'SHADOW': '陰影'};
              final isSelected = _style == s;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _style = s),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color:        isSelected ? const Color(0xFF06C755) : Colors.grey[100],
                        borderRadius: BorderRadius.circular(10),
                        border:       Border.all(
                          color: isSelected ? const Color(0xFF06C755) : Colors.grey[200]!,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        labels[s]!,
                        style: TextStyle(
                          color:      isSelected ? Colors.white : Colors.grey[700],
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          fontSize:   13,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),

          ElevatedButton(
            onPressed: () => widget.onApply(_colorToHex(_color), _width, _style),
            style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14)),
            child: const Text('套用邊框'),
          ),
        ],
      ),
    );
  }
}
