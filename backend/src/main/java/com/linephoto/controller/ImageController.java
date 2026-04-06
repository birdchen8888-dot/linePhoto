package com.linephoto.controller;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;

/**
 * 靜態圖片提供 Controller
 * 讓前端可以透過 /api/images/{filename} 取得圖片
 */
@RestController
@RequestMapping("/api/images")
public class ImageController {

    @Value("${upload.dir}")
    private String uploadDir;

    @Value("${upload.sticker-dir}")
    private String stickerDir;

    @GetMapping("/{filename}")
    public ResponseEntity<byte[]> getImage(@PathVariable String filename) throws IOException {
        // 先找 sticker-dir
        Path filePath = Paths.get(stickerDir, filename);
        if (!Files.exists(filePath)) {
            // 再找 upload-dir
            filePath = Paths.get(uploadDir, filename);
        }

        if (!Files.exists(filePath)) {
            return ResponseEntity.notFound().build();
        }

        byte[] imageBytes = Files.readAllBytes(filePath);
        String contentType = Files.probeContentType(filePath);
        if (contentType == null) contentType = "image/png";

        return ResponseEntity.ok()
                .contentType(MediaType.parseMediaType(contentType))
                .body(imageBytes);
    }
}
