class Sticker {
  final int id;
  final String name;
  final String? originalUrl;
  final String? processedUrl;
  final String? thumbnailUrl;
  final String source; // UPLOAD | AI
  final String? prompt;
  final int? width;
  final int? height;
  final DateTime? createdAt;

  const Sticker({
    required this.id,
    required this.name,
    this.originalUrl,
    this.processedUrl,
    this.thumbnailUrl,
    required this.source,
    this.prompt,
    this.width,
    this.height,
    this.createdAt,
  });

  factory Sticker.fromJson(Map<String, dynamic> json) => Sticker(
        id:           json['id'] as int,
        name:         json['name'] as String,
        originalUrl:  json['originalUrl'] as String?,
        processedUrl: json['processedUrl'] as String?,
        thumbnailUrl: json['thumbnailUrl'] as String?,
        source:       json['source'] as String? ?? 'UPLOAD',
        prompt:       json['prompt'] as String?,
        width:        json['width'] as int?,
        height:       json['height'] as int?,
        createdAt:    json['createdAt'] != null
            ? DateTime.tryParse(json['createdAt'] as String)
            : null,
      );

  bool get isAi => source == 'AI';

  String get displayUrl => processedUrl ?? originalUrl ?? '';
}
