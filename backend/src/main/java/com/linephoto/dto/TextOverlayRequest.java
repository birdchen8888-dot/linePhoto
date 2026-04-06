package com.linephoto.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class TextOverlayRequest {

    @NotNull
    private Long stickerId;

    @NotBlank
    private String text;

    /** 字型名稱，例如 "微軟正黑體" 或 "Arial" */
    private String fontName = "Arial";

    /** 字型大小 (px) */
    private int fontSize = 36;

    /** 文字顏色 (hex)，例如 "#FFFFFF" */
    private String color = "#FFFFFF";

    /** 描邊顏色 (hex) */
    private String strokeColor = "#000000";

    /** 描邊寬度 (px) */
    private int strokeWidth = 2;

    /** 文字 X 座標（相對於圖片寬度的百分比 0~100）*/
    private double x = 50;

    /** 文字 Y 座標（相對於圖片高度的百分比 0~100）*/
    private double y = 85;

    /** 文字對齊方式：LEFT / CENTER / RIGHT */
    private String align = "CENTER";

    /** 是否粗體 */
    private boolean bold = false;
}
