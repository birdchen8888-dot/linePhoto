import 'dart:io';
import 'package:flutter/material.dart';
import '../models/sticker.dart';
import '../services/api_service.dart';

class StickerProvider extends ChangeNotifier {
  final _api = ApiService();

  List<Sticker> _stickers = [];
  Sticker? _current;
  bool _loading = false;
  String? _error;

  List<Sticker> get stickers => _stickers;
  Sticker?      get current  => _current;
  bool          get loading  => _loading;
  String?       get error    => _error;

  List<Sticker> get uploadedStickers => _stickers.where((s) => !s.isAi).toList();
  List<Sticker> get aiStickers       => _stickers.where((s) => s.isAi).toList();

  // ─────────────────────────────────────────────
  void _setLoading(bool v) { _loading = v; notifyListeners(); }
  void _setError(String? e) { _error = e; notifyListeners(); }
  void clearError() { _error = null; notifyListeners(); }

  // ─────────────────────────────────────────────
  // 取得所有貼圖
  // ─────────────────────────────────────────────
  Future<void> fetchAll() async {
    _setLoading(true);
    _setError(null);
    try {
      _stickers = await _api.getAllStickers();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // ─────────────────────────────────────────────
  // 上傳圖片
  // ─────────────────────────────────────────────
  Future<Sticker?> uploadImage(File file, {String? name}) async {
    _setLoading(true);
    _setError(null);
    try {
      final result = await _api.uploadImage(file, name: name);
      _stickers.insert(0, result);
      _current = result;
      notifyListeners();
      return result;
    } catch (e) {
      _setError(e.toString());
      return null;
    } finally {
      _setLoading(false);
    }
  }

  // ─────────────────────────────────────────────
  // AI 生成
  // ─────────────────────────────────────────────
  Future<List<Sticker>> generateAi({
    required String prompt,
    String style = 'cute cartoon sticker',
    int count = 1,
  }) async {
    _setLoading(true);
    _setError(null);
    try {
      final results = await _api.generateWithAi(
        prompt: prompt,
        style: style,
        count: count,
      );
      _stickers.insertAll(0, results);
      if (results.isNotEmpty) _current = results.first;
      notifyListeners();
      return results;
    } catch (e) {
      _setError(e.toString());
      return [];
    } finally {
      _setLoading(false);
    }
  }

  // ─────────────────────────────────────────────
  // 後製通用
  // ─────────────────────────────────────────────
  Future<Sticker?> _runProcess(Future<Sticker> Function() call) async {
    _setLoading(true);
    _setError(null);
    try {
      final result = await call();
      _current = result;
      final idx = _stickers.indexWhere((s) => s.id == result.id);
      if (idx >= 0) {
        _stickers[idx] = result;
      }
      notifyListeners();
      return result;
    } catch (e) {
      _setError(e.toString());
      return null;
    } finally {
      _setLoading(false);
    }
  }

  Future<Sticker?> addText({
    required int stickerId,
    required String text,
    int fontSize = 36,
    String color = '#FFFFFF',
    String strokeColor = '#000000',
    double x = 50,
    double y = 85,
    String align = 'CENTER',
    bool bold = false,
  }) =>
      _runProcess(() => _api.addText(
            stickerId: stickerId,
            text: text,
            fontSize: fontSize,
            color: color,
            strokeColor: strokeColor,
            x: x,
            y: y,
            align: align,
            bold: bold,
          ));

  Future<Sticker?> applyFilter(int stickerId, String filterType, int intensity) =>
      _runProcess(() => _api.applyFilter(
            stickerId: stickerId,
            filterType: filterType,
            intensity: intensity,
          ));

  Future<Sticker?> addFrame(int stickerId, String color, int width, String style) =>
      _runProcess(() => _api.addFrame(
            stickerId: stickerId,
            color: color,
            width: width,
            style: style,
          ));

  Future<Sticker?> removeBg(int stickerId) =>
      _runProcess(() => _api.removeBg(stickerId));

  Future<Sticker?> resize(int stickerId) =>
      _runProcess(() => _api.resize(stickerId));

  Future<Sticker?> reset(int stickerId) =>
      _runProcess(() => _api.reset(stickerId));

  // ─────────────────────────────────────────────
  // 刪除
  // ─────────────────────────────────────────────
  Future<void> deleteSticker(int id) async {
    _setLoading(true);
    try {
      await _api.deleteSticker(id);
      _stickers.removeWhere((s) => s.id == id);
      if (_current?.id == id) _current = null;
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // ─────────────────────────────────────────────
  // 設定當前貼圖
  // ─────────────────────────────────────────────
  void setCurrent(Sticker? s) {
    _current = s;
    notifyListeners();
  }

  String fullUrl(String path) => _api.fullImageUrl(path);
}
