package com.linephoto.dto;

import lombok.Builder;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@Builder
public class StickerResponse {
    private Long id;
    private String name;
    private String originalUrl;
    private String processedUrl;
    private String thumbnailUrl;
    private String source;
    private String prompt;
    private Integer width;
    private Integer height;
    private LocalDateTime createdAt;
}
