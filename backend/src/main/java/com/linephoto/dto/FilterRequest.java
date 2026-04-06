package com.linephoto.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class FilterRequest {

    @NotNull
    private Long stickerId;

    /**
     * 濾鏡類型：
     * GRAYSCALE  - 黑白
     * SEPIA      - 復古棕褐
     * BRIGHTNESS - 調整亮度
     * CONTRAST   - 調整對比
     * BLUR       - 模糊
     * SHARPEN    - 銳化
     */
    @NotNull
    private FilterType filterType;

    /** 濾鏡強度 0~100 */
    private int intensity = 50;

    public enum FilterType {
        GRAYSCALE, SEPIA, BRIGHTNESS, CONTRAST, BLUR, SHARPEN
    }
}
