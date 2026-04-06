package com.linephoto.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class FrameRequest {

    @NotNull
    private Long stickerId;

    /** 邊框顏色 (hex)，例如 "#FF0000" */
    private String color = "#FFFFFF";

    /** 邊框寬度 (px) */
    private int width = 10;

    /** 邊框類型：SOLID / ROUNDED / SHADOW */
    private String style = "SOLID";

    /** 圓角半徑（當 style=ROUNDED 時有效）*/
    private int cornerRadius = 20;
}
