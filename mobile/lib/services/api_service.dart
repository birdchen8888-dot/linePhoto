import 'dart:io';
import 'package:dio/dio.dart';
import '../models/sticker.dart';

class ApiService {
  // ── 修改此處為你的後端 IP（模擬器使用 10.0.2.2，實機請填 Wi-Fi IP）
  static const String _baseUrl = 'http://10.0.2.2:8080/api';

  late final Dio _dio;

  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 60),
      headers: {'Content-Type': 'application/json'},
    ));
  }

  // ─────────────────────────────────────────────
  // 取得所有貼圖
  // ─────────────────────────────────────────────
  Future<List<Sticker>> getAllStickers() async {
    final res = await _dio.get('/stickers');
    return (res.data as List)
        .map((e) => Sticker.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ─────────────────────────────────────────────
  // 取得單一貼圖
  // ─────────────────────────────────────────────
  Future<Sticker> getStickerById(int id) async {
    final res = await _dio.get('/stickers/$id');
    return Sticker.fromJson(res.data as Map<String, dynamic>);
  }

  // ─────────────────────────────────────────────
  // 上傳圖片
  // ─────────────────────────────────────────────
  Future<Sticker> uploadImage(File imageFile, {String? name}) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        imageFile.path,
        filename: imageFile.uri.pathSegments.last,
      ),
      if (name != null) 'name': name,
    });
    final res = await _dio.post(
      '/stickers/upload',
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );
    return Sticker.fromJson(res.data as Map<String, dynamic>);
  }

  // ─────────────────────────────────────────────
  // AI 生成
  // ─────────────────────────────────────────────
  Future<List<Sticker>> generateWithAi({
    required String prompt,
    String style = 'cute cartoon sticker',
    int count = 1,
  }) async {
    final res = await _dio.post('/stickers/ai/generate', data: {
      'prompt': prompt,
      'style': style,
      'count': count,
    });
    return (res.data as List)
        .map((e) => Sticker.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ─────────────────────────────────────────────
  // 後製：加文字
  // ─────────────────────────────────────────────
  Future<Sticker> addText({
    required int stickerId,
    required String text,
    String fontName = 'Arial',
    int fontSize = 36,
    String color = '#FFFFFF',
    String strokeColor = '#000000',
    int strokeWidth = 2,
    double x = 50,
    double y = 85,
    String align = 'CENTER',
    bool bold = false,
  }) async {
    final res = await _dio.post('/stickers/process/text', data: {
      'stickerId': stickerId,
      'text': text,
      'fontName': fontName,
      'fontSize': fontSize,
      'color': color,
      'strokeColor': strokeColor,
      'strokeWidth': strokeWidth,
      'x': x,
      'y': y,
      'align': align,
      'bold': bold,
    });
    return Sticker.fromJson(res.data as Map<String, dynamic>);
  }

  // ─────────────────────────────────────────────
  // 後製：套用濾鏡
  // ─────────────────────────────────────────────
  Future<Sticker> applyFilter({
    required int stickerId,
    required String filterType,
    int intensity = 50,
  }) async {
    final res = await _dio.post('/stickers/process/filter', data: {
      'stickerId': stickerId,
      'filterType': filterType,
      'intensity': intensity,
    });
    return Sticker.fromJson(res.data as Map<String, dynamic>);
  }

  // ─────────────────────────────────────────────
  // 後製：加邊框
  // ─────────────────────────────────────────────
  Future<Sticker> addFrame({
    required int stickerId,
    String color = '#FFFFFF',
    int width = 10,
    String style = 'SOLID',
    int cornerRadius = 20,
  }) async {
    final res = await _dio.post('/stickers/process/frame', data: {
      'stickerId': stickerId,
      'color': color,
      'width': width,
      'style': style,
      'cornerRadius': cornerRadius,
    });
    return Sticker.fromJson(res.data as Map<String, dynamic>);
  }

  // ─────────────────────────────────────────────
  // 後製：背景移除
  // ─────────────────────────────────────────────
  Future<Sticker> removeBg(int stickerId) async {
    final res = await _dio.post('/stickers/$stickerId/process/remove-bg');
    return Sticker.fromJson(res.data as Map<String, dynamic>);
  }

  // ─────────────────────────────────────────────
  // 後製：調整至 LINE 規格
  // ─────────────────────────────────────────────
  Future<Sticker> resize(int stickerId) async {
    final res = await _dio.post('/stickers/$stickerId/process/resize');
    return Sticker.fromJson(res.data as Map<String, dynamic>);
  }

  // ─────────────────────────────────────────────
  // 還原
  // ─────────────────────────────────────────────
  Future<Sticker> reset(int stickerId) async {
    final res = await _dio.post('/stickers/$stickerId/reset');
    return Sticker.fromJson(res.data as Map<String, dynamic>);
  }

  // ─────────────────────────────────────────────
  // 刪除
  // ─────────────────────────────────────────────
  Future<void> deleteSticker(int stickerId) async {
    await _dio.delete('/stickers/$stickerId');
  }

  // ─────────────────────────────────────────────
  // 取得圖片完整 URL
  // ─────────────────────────────────────────────
  String fullImageUrl(String relativePath) {
    if (relativePath.startsWith('http')) return relativePath;
    return '$_baseUrl$relativePath';
  }
}
