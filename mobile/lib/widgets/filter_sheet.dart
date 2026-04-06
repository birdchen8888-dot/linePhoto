import 'package:flutter/material.dart';

class FilterSheet extends StatefulWidget {
  final int stickerId;
  final void Function(String filterType, int intensity) onApply;

  const FilterSheet({
    super.key,
    required this.stickerId,
    required this.onApply,
  });

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  String _selected  = 'GRAYSCALE';
  int    _intensity = 50;

  static const _filters = [
    {'type': 'GRAYSCALE',  'label': '⚫ 黑白'},
    {'type': 'SEPIA',      'label': '🟤 復古'},
    {'type': 'BRIGHTNESS', 'label': '☀️ 亮度'},
    {'type': 'CONTRAST',   'label': '🔲 對比'},
    {'type': 'BLUR',       'label': '🌫 模糊'},
    {'type': 'SHARPEN',    'label': '🔍 銳化'},
  ];

  bool get _hasIntensity =>
      ['BRIGHTNESS', 'CONTRAST', 'BLUR'].contains(_selected);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('🎨 套用濾鏡',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),

          // 濾鏡選擇網格
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 2.5,
            physics: const NeverScrollableScrollPhysics(),
            children: _filters.map((f) {
              final isSelected = _selected == f['type'];
              return GestureDetector(
                onTap: () => setState(() => _selected = f['type']!),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  decoration: BoxDecoration(
                    color:        isSelected ? const Color(0xFF06C755) : Colors.grey[100],
                    borderRadius: BorderRadius.circular(10),
                    border:       Border.all(
                      color: isSelected ? const Color(0xFF06C755) : Colors.grey[200]!,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    f['label']!,
                    style: TextStyle(
                      fontSize:   12,
                      color:      isSelected ? Colors.white : Colors.grey[700],
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          // 強度滑桿（部分濾鏡才顯示）
          if (_hasIntensity) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Text('強度', style: TextStyle(fontSize: 13)),
                Expanded(
                  child: Slider(
                    value:      _intensity.toDouble(),
                    min:        0,
                    max:        100,
                    divisions:  20,
                    activeColor: const Color(0xFF06C755),
                    onChanged:  (v) => setState(() => _intensity = v.toInt()),
                  ),
                ),
                Text('$_intensity', style: const TextStyle(fontSize: 13)),
              ],
            ),
          ],

          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => widget.onApply(_selected, _intensity),
            style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14)),
            child: const Text('套用濾鏡'),
          ),
        ],
      ),
    );
  }
}
