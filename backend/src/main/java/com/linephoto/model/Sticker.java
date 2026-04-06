package com.linephoto.model;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Entity
@Table(name = "stickers")
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class Sticker {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String name;

    /** 原始上傳檔案路徑 */
    @Column(name = "original_path")
    private String originalPath;

    /** 後製完成的貼圖路徑 */
    @Column(name = "processed_path")
    private String processedPath;

    /** 縮圖路徑 */
    @Column(name = "thumbnail_path")
    private String thumbnailPath;

    /** 產生方式：UPLOAD / AI */
    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private StickerSource source;

    /** AI 生成時使用的 prompt */
    @Column(length = 1000)
    private String prompt;

    /** 圖片寬度 */
    private Integer width;

    /** 圖片高度 */
    private Integer height;

    @Column(name = "created_at")
    private LocalDateTime createdAt;

    @Column(name = "updated_at")
    private LocalDateTime updatedAt;

    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
        updatedAt = LocalDateTime.now();
    }

    @PreUpdate
    protected void onUpdate() {
        updatedAt = LocalDateTime.now();
    }

    public enum StickerSource {
        UPLOAD, AI
    }
}
