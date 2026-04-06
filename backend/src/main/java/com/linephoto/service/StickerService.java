package com.linephoto.service;

import com.linephoto.dto.*;
import com.linephoto.model.Sticker;
import com.linephoto.repository.StickerRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.List;
import java.util.stream.Collectors;

@Slf4j
@Service
@RequiredArgsConstructor
public class StickerService {

    private final StickerRepository stickerRepository;
    private final ImageProcessingService imageProcessingService;
    private final AiGenerationService aiGenerationService;
    private final BackgroundRemovalService backgroundRemovalService;

    // ─────────────────────────────────────────────
    // 上傳貼圖
    // ─────────────────────────────────────────────

    public StickerResponse uploadSticker(MultipartFile file, String name) throws IOException {
        String originalPath = imageProcessingService.saveUploadedFile(file);

        // 自動調整至 LINE 規格
        String processedPath = imageProcessingService.resizeToLineSpec(originalPath);

        Sticker sticker = Sticker.builder()
                .name(name != null ? name : file.getOriginalFilename())
                .originalPath(originalPath)
                .processedPath(processedPath)
                .width(370)
                .height(320)
                .source(Sticker.StickerSource.UPLOAD)
                .build();

        return toResponse(stickerRepository.save(sticker));
    }

    // ─────────────────────────────────────────────
    // AI 生成貼圖
    // ─────────────────────────────────────────────

    public List<StickerResponse> generateWithAi(AiGenerateRequest req) throws IOException {
        List<String> imageUrls = aiGenerationService.generateImages(req.getPrompt(), req.getStyle(), req.getCount());

        return imageUrls.stream().map(url -> {
            try {
                byte[] imageBytes = aiGenerationService.downloadImage(url);
                String savedPath = imageProcessingService.saveImageFromBytes(imageBytes, "png");
                String processedPath = imageProcessingService.resizeToLineSpec(savedPath);

                Sticker sticker = Sticker.builder()
                        .name("AI生成_" + req.getPrompt().substring(0, Math.min(20, req.getPrompt().length())))
                        .originalPath(savedPath)
                        .processedPath(processedPath)
                        .width(370)
                        .height(320)
                        .source(Sticker.StickerSource.AI)
                        .prompt(req.getPrompt())
                        .build();

                return toResponse(stickerRepository.save(sticker));
            } catch (IOException e) {
                log.error("儲存 AI 圖片失敗", e);
                throw new RuntimeException(e);
            }
        }).collect(Collectors.toList());
    }

    // ─────────────────────────────────────────────
    // 後製 API
    // ─────────────────────────────────────────────

    public StickerResponse addTextOverlay(TextOverlayRequest req) throws IOException {
        Sticker sticker = getSticker(req.getStickerId());
        String newPath = imageProcessingService.addTextOverlay(sticker.getProcessedPath(), req);
        sticker.setProcessedPath(newPath);
        return toResponse(stickerRepository.save(sticker));
    }

    public StickerResponse addFrame(FrameRequest req) throws IOException {
        Sticker sticker = getSticker(req.getStickerId());
        String newPath = imageProcessingService.addFrame(sticker.getProcessedPath(), req);
        sticker.setProcessedPath(newPath);
        return toResponse(stickerRepository.save(sticker));
    }

    public StickerResponse applyFilter(FilterRequest req) throws IOException {
        Sticker sticker = getSticker(req.getStickerId());
        String newPath = imageProcessingService.applyFilter(sticker.getProcessedPath(), req);
        sticker.setProcessedPath(newPath);
        return toResponse(stickerRepository.save(sticker));
    }

    public StickerResponse removeBackground(Long stickerId) throws IOException {
        Sticker sticker = getSticker(stickerId);
        byte[] resultBytes = backgroundRemovalService.removeBackground(sticker.getProcessedPath());
        String newPath = imageProcessingService.applyRemovedBackground(sticker.getProcessedPath(), resultBytes);
        sticker.setProcessedPath(newPath);
        return toResponse(stickerRepository.save(sticker));
    }

    public StickerResponse resizeToLineSpec(Long stickerId) throws IOException {
        Sticker sticker = getSticker(stickerId);
        String newPath = imageProcessingService.resizeToLineSpec(sticker.getProcessedPath());
        sticker.setProcessedPath(newPath);
        sticker.setWidth(370);
        sticker.setHeight(320);
        return toResponse(stickerRepository.save(sticker));
    }

    /**
     * 還原至原始上傳圖片
     */
    public StickerResponse resetToOriginal(Long stickerId) throws IOException {
        Sticker sticker = getSticker(stickerId);
        String processedPath = imageProcessingService.resizeToLineSpec(sticker.getOriginalPath());
        sticker.setProcessedPath(processedPath);
        return toResponse(stickerRepository.save(sticker));
    }

    // ─────────────────────────────────────────────
    // 查詢 / 刪除
    // ─────────────────────────────────────────────

    public List<StickerResponse> getAllStickers() {
        return stickerRepository.findAllByOrderByCreatedAtDesc()
                .stream().map(this::toResponse).collect(Collectors.toList());
    }

    public StickerResponse getStickerById(Long id) {
        return toResponse(getSticker(id));
    }

    public void deleteSticker(Long id) {
        stickerRepository.deleteById(id);
    }

    // ─────────────────────────────────────────────
    // 工具方法
    // ─────────────────────────────────────────────

    private Sticker getSticker(Long id) {
        return stickerRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("貼圖不存在: " + id));
    }

    private StickerResponse toResponse(Sticker sticker) {
        return StickerResponse.builder()
                .id(sticker.getId())
                .name(sticker.getName())
                .originalUrl(imageProcessingService.getPublicUrl(sticker.getOriginalPath()))
                .processedUrl(imageProcessingService.getPublicUrl(sticker.getProcessedPath()))
                .thumbnailUrl(imageProcessingService.getPublicUrl(sticker.getThumbnailPath()))
                .source(sticker.getSource().name())
                .prompt(sticker.getPrompt())
                .width(sticker.getWidth())
                .height(sticker.getHeight())
                .createdAt(sticker.getCreatedAt())
                .build();
    }
}
