package com.linephoto.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class AiGenerateRequest {

    @NotBlank
    private String prompt;

    /** 圖片風格提示（可選），例如 "cute cartoon", "anime" */
    private String style = "cute cartoon sticker";

    /** 產生數量（1~4）*/
    private int count = 1;
}
