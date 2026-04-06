package com.linephoto.service;

import com.linephoto.dto.FilterRequest;
import com.linephoto.dto.FrameRequest;
import com.linephoto.dto.TextOverlayRequest;
import lombok.extern.slf4j.Slf4j;
import net.coobird.thumbnailator.Thumbnails;
import org.imgscalr.Scalr;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import javax.imageio.ImageIO;
import java.awt.*;
import java.awt.geom.RoundRectangle2D;
import java.awt.image.BufferedImage;
import java.awt.image.ConvolveOp;
import java.awt.image.Kernel;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.UUID;

@Slf4j
@Service
public class ImageProcessingService {

    /** LINE 貼圖主圖規格 */
    private static final int LINE_WIDTH = 370;
    private static final int LINE_HEIGHT = 320;

    @Value("${upload.dir}")
    private String uploadDir;

    @Value("${upload.sticker-dir}")
    private String stickerDir;

    // ─────────────────────────────────────────────
    // 檔案儲存
    // ─────────────────────────────────────────────

    /**
     * 儲存上傳的原始圖片，回傳相對路徑
     */
    public String saveUploadedFile(MultipartFile file) throws IOException {
        ensureDirectoryExists(uploadDir);
        String filename = UUID.randomUUID() + getExtension(file.getOriginalFilename());
        Path dest = Paths.get(uploadDir, filename);
        file.transferTo(dest.toFile());
        return dest.toString();
    }

    /**
     * 從 URL 下載圖片並儲存（AI 生成後使用）
     */
    public String saveImageFromBytes(byte[] imageBytes, String ext) throws IOException {
        ensureDirectoryExists(stickerDir);
        String filename = UUID.randomUUID() + "." + ext;
        Path dest = Paths.get(stickerDir, filename);
        Files.write(dest, imageBytes);
        return dest.toString();
    }

    // ─────────────────────────────────────────────
    // LINE 規格調整
    // ─────────────────────────────────────────────

    /**
     * 調整圖片至 LINE 貼圖規格 (370×320)，保持比例並補白邊
     */
    public String resizeToLineSpec(String imagePath) throws IOException {
        BufferedImage original = ImageIO.read(new File(imagePath));
        BufferedImage resized = resizeWithPadding(original, LINE_WIDTH, LINE_HEIGHT);
        return saveBufferedImage(resized, imagePath, "resized");
    }

    private BufferedImage resizeWithPadding(BufferedImage src, int targetW, int targetH) {
        // 計算縮放比例（保持比例）
        double scaleX = (double) targetW / src.getWidth();
        double scaleY = (double) targetH / src.getHeight();
        double scale = Math.min(scaleX, scaleY);

        int newW = (int) (src.getWidth() * scale);
        int newH = (int) (src.getHeight() * scale);

        BufferedImage scaled = Scalr.resize(src, Scalr.Method.QUALITY, newW, newH);

        // 建立白底畫布
        BufferedImage canvas = new BufferedImage(targetW, targetH, BufferedImage.TYPE_INT_ARGB);
        Graphics2D g2d = canvas.createGraphics();
        g2d.setRenderingHint(RenderingHints.KEY_INTERPOLATION, RenderingHints.VALUE_INTERPOLATION_BICUBIC);
        g2d.setColor(new Color(0, 0, 0, 0)); // 透明背景
        g2d.fillRect(0, 0, targetW, targetH);

        int x = (targetW - newW) / 2;
        int y = (targetH - newH) / 2;
        g2d.drawImage(scaled, x, y, null);
        g2d.dispose();

        return canvas;
    }

    // ─────────────────────────────────────────────
    // 背景移除（呼叫 remove.bg API）
    // ─────────────────────────────────────────────

    /**
     * 背景移除後回傳新的圖片路徑（由 BackgroundRemovalService 處理 HTTP）
     */
    public String applyRemovedBackground(String imagePath, byte[] resultBytes) throws IOException {
        return saveImageFromBytes(resultBytes, "png");
    }

    // ─────────────────────────────────────────────
    // 文字疊加
    // ─────────────────────────────────────────────

    public String addTextOverlay(String imagePath, TextOverlayRequest req) throws IOException {
        BufferedImage image = ImageIO.read(new File(imagePath));
        Graphics2D g2d = image.createGraphics();

        // 啟用抗鋸齒
        g2d.setRenderingHint(RenderingHints.KEY_ANTIALIASING, RenderingHints.VALUE_ANTIALIAS_ON);
        g2d.setRenderingHint(RenderingHints.KEY_TEXT_ANTIALIASING, RenderingHints.VALUE_TEXT_ANTIALIAS_ON);

        int fontStyle = req.isBold() ? Font.BOLD : Font.PLAIN;
        Font font = new Font(req.getFontName(), fontStyle, req.getFontSize());
        g2d.setFont(font);

        FontMetrics fm = g2d.getFontMetrics();
        int textWidth = fm.stringWidth(req.getText());
        int textHeight = fm.getHeight();

        // 計算實際座標
        int imgW = image.getWidth();
        int imgH = image.getHeight();
        int baseX = (int) (imgW * req.getX() / 100.0);
        int baseY = (int) (imgH * req.getY() / 100.0);

        // 對齊調整
        int drawX = switch (req.getAlign().toUpperCase()) {
            case "CENTER" -> baseX - textWidth / 2;
            case "RIGHT"  -> baseX - textWidth;
            default       -> baseX;
        };

        // 描邊
        if (req.getStrokeWidth() > 0) {
            g2d.setColor(Color.decode(req.getStrokeColor()));
            g2d.setStroke(new BasicStroke(req.getStrokeWidth() * 2.0f));
            for (int dx = -req.getStrokeWidth(); dx <= req.getStrokeWidth(); dx++) {
                for (int dy = -req.getStrokeWidth(); dy <= req.getStrokeWidth(); dy++) {
                    g2d.drawString(req.getText(), drawX + dx, baseY + dy);
                }
            }
        }

        // 文字本體
        g2d.setColor(Color.decode(req.getColor()));
        g2d.drawString(req.getText(), drawX, baseY);
        g2d.dispose();

        return saveBufferedImage(image, imagePath, "text");
    }

    // ─────────────────────────────────────────────
    // 邊框
    // ─────────────────────────────────────────────

    public String addFrame(String imagePath, FrameRequest req) throws IOException {
        BufferedImage image = ImageIO.read(new File(imagePath));
        int w = image.getWidth();
        int h = image.getHeight();
        int bw = req.getWidth();

        BufferedImage canvas = new BufferedImage(w + bw * 2, h + bw * 2, BufferedImage.TYPE_INT_ARGB);
        Graphics2D g2d = canvas.createGraphics();
        g2d.setRenderingHint(RenderingHints.KEY_ANTIALIASING, RenderingHints.VALUE_ANTIALIAS_ON);

        Color frameColor = Color.decode(req.getColor());

        switch (req.getStyle().toUpperCase()) {
            case "ROUNDED" -> {
                g2d.setColor(frameColor);
                g2d.fill(new RoundRectangle2D.Float(0, 0, canvas.getWidth(), canvas.getHeight(),
                        req.getCornerRadius(), req.getCornerRadius()));
            }
            case "SHADOW" -> {
                g2d.setColor(new Color(0, 0, 0, 100));
                g2d.fillRoundRect(bw + 4, bw + 4, w, h, 10, 10);
                g2d.setColor(frameColor);
                g2d.fillRect(0, 0, canvas.getWidth() - bw, canvas.getHeight() - bw);
            }
            default -> { // SOLID
                g2d.setColor(frameColor);
                g2d.fillRect(0, 0, canvas.getWidth(), canvas.getHeight());
            }
        }

        g2d.drawImage(image, bw, bw, null);
        g2d.dispose();

        return saveBufferedImage(canvas, imagePath, "frame");
    }

    // ─────────────────────────────────────────────
    // 濾鏡
    // ─────────────────────────────────────────────

    public String applyFilter(String imagePath, FilterRequest req) throws IOException {
        BufferedImage image = ImageIO.read(new File(imagePath));

        BufferedImage result = switch (req.getFilterType()) {
            case GRAYSCALE  -> applyGrayscale(image);
            case SEPIA      -> applySepia(image);
            case BRIGHTNESS -> applyBrightness(image, req.getIntensity());
            case CONTRAST   -> applyContrast(image, req.getIntensity());
            case BLUR       -> applyBlur(image, req.getIntensity());
            case SHARPEN    -> applySharpen(image);
        };

        return saveBufferedImage(result, imagePath, "filter_" + req.getFilterType().name().toLowerCase());
    }

    private BufferedImage applyGrayscale(BufferedImage src) {
        BufferedImage result = new BufferedImage(src.getWidth(), src.getHeight(), BufferedImage.TYPE_INT_ARGB);
        Graphics2D g = result.createGraphics();
        g.drawImage(src, 0, 0, null);
        g.dispose();

        for (int y = 0; y < result.getHeight(); y++) {
            for (int x = 0; x < result.getWidth(); x++) {
                int rgb = result.getRGB(x, y);
                int a = (rgb >> 24) & 0xff;
                int r = (rgb >> 16) & 0xff;
                int g2 = (rgb >> 8) & 0xff;
                int b = rgb & 0xff;
                int gray = (int) (0.299 * r + 0.587 * g2 + 0.114 * b);
                result.setRGB(x, y, (a << 24) | (gray << 16) | (gray << 8) | gray);
            }
        }
        return result;
    }

    private BufferedImage applySepia(BufferedImage src) {
        BufferedImage result = new BufferedImage(src.getWidth(), src.getHeight(), BufferedImage.TYPE_INT_ARGB);
        for (int y = 0; y < src.getHeight(); y++) {
            for (int x = 0; x < src.getWidth(); x++) {
                int rgb = src.getRGB(x, y);
                int a = (rgb >> 24) & 0xff;
                int r = (rgb >> 16) & 0xff;
                int g = (rgb >> 8) & 0xff;
                int b = rgb & 0xff;

                int nr = Math.min(255, (int) (r * 0.393 + g * 0.769 + b * 0.189));
                int ng = Math.min(255, (int) (r * 0.349 + g * 0.686 + b * 0.168));
                int nb = Math.min(255, (int) (r * 0.272 + g * 0.534 + b * 0.131));

                result.setRGB(x, y, (a << 24) | (nr << 16) | (ng << 8) | nb);
            }
        }
        return result;
    }

    private BufferedImage applyBrightness(BufferedImage src, int intensity) {
        // intensity: 0~100, 50 = 不變, >50 = 變亮, <50 = 變暗
        float factor = 0.5f + (intensity / 100.0f);
        BufferedImage result = new BufferedImage(src.getWidth(), src.getHeight(), BufferedImage.TYPE_INT_ARGB);
        for (int y = 0; y < src.getHeight(); y++) {
            for (int x = 0; x < src.getWidth(); x++) {
                int rgb = src.getRGB(x, y);
                int a = (rgb >> 24) & 0xff;
                int r = Math.min(255, (int) (((rgb >> 16) & 0xff) * factor));
                int g = Math.min(255, (int) (((rgb >> 8) & 0xff) * factor));
                int b = Math.min(255, (int) ((rgb & 0xff) * factor));
                result.setRGB(x, y, (a << 24) | (r << 16) | (g << 8) | b);
            }
        }
        return result;
    }

    private BufferedImage applyContrast(BufferedImage src, int intensity) {
        float factor = (259.0f * (intensity + 255)) / (255.0f * (259 - intensity));
        BufferedImage result = new BufferedImage(src.getWidth(), src.getHeight(), BufferedImage.TYPE_INT_ARGB);
        for (int y = 0; y < src.getHeight(); y++) {
            for (int x = 0; x < src.getWidth(); x++) {
                int rgb = src.getRGB(x, y);
                int a = (rgb >> 24) & 0xff;
                int r = Math.min(255, Math.max(0, (int) (factor * (((rgb >> 16) & 0xff) - 128) + 128)));
                int g = Math.min(255, Math.max(0, (int) (factor * (((rgb >> 8) & 0xff) - 128) + 128)));
                int b = Math.min(255, Math.max(0, (int) (factor * ((rgb & 0xff) - 128) + 128)));
                result.setRGB(x, y, (a << 24) | (r << 16) | (g << 8) | b);
            }
        }
        return result;
    }

    private BufferedImage applyBlur(BufferedImage src, int intensity) {
        int size = Math.max(3, (intensity / 20) * 2 + 1); // 確保為奇數
        float[] data = new float[size * size];
        java.util.Arrays.fill(data, 1.0f / (size * size));
        Kernel kernel = new Kernel(size, size, data);
        ConvolveOp op = new ConvolveOp(kernel, ConvolveOp.EDGE_NO_OP, null);
        return op.filter(src, null);
    }

    private BufferedImage applySharpen(BufferedImage src) {
        float[] sharpenKernel = {
            0f, -1f, 0f,
           -1f,  5f, -1f,
            0f, -1f, 0f
        };
        Kernel kernel = new Kernel(3, 3, sharpenKernel);
        ConvolveOp op = new ConvolveOp(kernel, ConvolveOp.EDGE_NO_OP, null);
        return op.filter(src, null);
    }

    // ─────────────────────────────────────────────
    // 貼紙疊圖
    // ─────────────────────────────────────────────

    public String addStickerOverlay(String baseImagePath, String overlayImagePath,
                                    int x, int y, int width, int height) throws IOException {
        BufferedImage base = ImageIO.read(new File(baseImagePath));
        BufferedImage overlay = ImageIO.read(new File(overlayImagePath));

        BufferedImage scaledOverlay = Scalr.resize(overlay, Scalr.Method.QUALITY, width, height);

        Graphics2D g2d = base.createGraphics();
        g2d.setRenderingHint(RenderingHints.KEY_INTERPOLATION, RenderingHints.VALUE_INTERPOLATION_BICUBIC);
        g2d.drawImage(scaledOverlay, x, y, null);
        g2d.dispose();

        return saveBufferedImage(base, baseImagePath, "overlay");
    }

    // ─────────────────────────────────────────────
    // 工具方法
    // ─────────────────────────────────────────────

    private String saveBufferedImage(BufferedImage image, String originalPath, String suffix) throws IOException {
        ensureDirectoryExists(stickerDir);
        String filename = UUID.randomUUID() + "_" + suffix + ".png";
        Path dest = Paths.get(stickerDir, filename);
        ImageIO.write(image, "PNG", dest.toFile());
        return dest.toString();
    }

    public byte[] readImageAsBytes(String imagePath) throws IOException {
        return Files.readAllBytes(Paths.get(imagePath));
    }

    public BufferedImage readImage(String imagePath) throws IOException {
        return ImageIO.read(new File(imagePath));
    }

    private void ensureDirectoryExists(String dir) throws IOException {
        Path path = Paths.get(dir);
        if (!Files.exists(path)) {
            Files.createDirectories(path);
        }
    }

    private String getExtension(String filename) {
        if (filename == null) return ".png";
        int idx = filename.lastIndexOf('.');
        return idx >= 0 ? filename.substring(idx) : ".png";
    }

    public String getPublicUrl(String filePath) {
        if (filePath == null) return null;
        return "/api/images/" + Paths.get(filePath).getFileName().toString();
    }
}
