package com.linephoto.controller;

import com.linephoto.dto.*;
import com.linephoto.service.StickerService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.List;

@Slf4j
@RestController
@RequestMapping("/api/stickers")
@RequiredArgsConstructor
public class StickerController {

    private final StickerService stickerService;

    // ─────────────────────────────────────────────
    // 查詢
    // ─────────────────────────────────────────────

    /** 取得所有貼圖 */
    @GetMapping
    public ResponseEntity<List<StickerResponse>> getAllStickers() {
        return ResponseEntity.ok(stickerService.getAllStickers());
    }

    /** 取得單一貼圖 */
    @GetMapping("/{id}")
    public ResponseEntity<StickerResponse> getStickerById(@PathVariable Long id) {
        return ResponseEntity.ok(stickerService.getStickerById(id));
    }

    // ─────────────────────────────────────────────
    // 上傳
    // ─────────────────────────────────────────────

    /** 上傳圖片並自動裁切至 LINE 規格 */
    @PostMapping("/upload")
    public ResponseEntity<StickerResponse> uploadSticker(
            @RequestParam("file") MultipartFile file,
            @RequestParam(value = "name", required = false) String name) throws IOException {
        return ResponseEntity.ok(stickerService.uploadSticker(file, name));
    }

    // ─────────────────────────────────────────────
    // AI 生成
    // ─────────────────────────────────────────────

    /** AI 生成貼圖 */
    @PostMapping("/ai/generate")
    public ResponseEntity<List<StickerResponse>> generateWithAi(
            @Valid @RequestBody AiGenerateRequest req) throws IOException {
        return ResponseEntity.ok(stickerService.generateWithAi(req));
    }

    // ─────────────────────────────────────────────
    // 後製 API
    // ─────────────────────────────────────────────

    /** 加文字 */
    @PostMapping("/process/text")
    public ResponseEntity<StickerResponse> addTextOverlay(
            @Valid @RequestBody TextOverlayRequest req) throws IOException {
        return ResponseEntity.ok(stickerService.addTextOverlay(req));
    }

    /** 加邊框 */
    @PostMapping("/process/frame")
    public ResponseEntity<StickerResponse> addFrame(
            @Valid @RequestBody FrameRequest req) throws IOException {
        return ResponseEntity.ok(stickerService.addFrame(req));
    }

    /** 套用濾鏡 */
    @PostMapping("/process/filter")
    public ResponseEntity<StickerResponse> applyFilter(
            @Valid @RequestBody FilterRequest req) throws IOException {
        return ResponseEntity.ok(stickerService.applyFilter(req));
    }

    /** 背景移除 */
    @PostMapping("/{id}/process/remove-bg")
    public ResponseEntity<StickerResponse> removeBackground(@PathVariable Long id) throws IOException {
        return ResponseEntity.ok(stickerService.removeBackground(id));
    }

    /** 調整至 LINE 規格 */
    @PostMapping("/{id}/process/resize")
    public ResponseEntity<StickerResponse> resizeToLineSpec(@PathVariable Long id) throws IOException {
        return ResponseEntity.ok(stickerService.resizeToLineSpec(id));
    }

    /** 還原至原始圖片 */
    @PostMapping("/{id}/reset")
    public ResponseEntity<StickerResponse> resetToOriginal(@PathVariable Long id) throws IOException {
        return ResponseEntity.ok(stickerService.resetToOriginal(id));
    }

    // ─────────────────────────────────────────────
    // 刪除
    // ─────────────────────────────────────────────

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteSticker(@PathVariable Long id) {
        stickerService.deleteSticker(id);
        return ResponseEntity.noContent().build();
    }
}
