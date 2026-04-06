package com.linephoto.service;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ObjectNode;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import okhttp3.*;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.TimeUnit;

@Slf4j
@Service
@RequiredArgsConstructor
public class AiGenerationService {

    @Value("${external.openai.api-key}")
    private String openAiApiKey;

    @Value("${external.openai.image-model}")
    private String imageModel;

    @Value("${external.openai.image-size}")
    private String imageSize;

    private static final String OPENAI_IMAGE_API = "https://api.openai.com/v1/images/generations";

    private final ObjectMapper objectMapper = new ObjectMapper();

    private OkHttpClient buildClient() {
        return new OkHttpClient.Builder()
                .connectTimeout(30, TimeUnit.SECONDS)
                .readTimeout(60, TimeUnit.SECONDS)
                .build();
    }

    /**
     * 呼叫 OpenAI DALL-E 產生圖片
     *
     * @param prompt  使用者描述
     * @param style   附加風格 (e.g., "cute cartoon sticker white background")
     * @param count   產生數量 (1~4)
     * @return 圖片 URL 清單
     */
    public List<String> generateImages(String prompt, String style, int count) throws IOException {
        String fullPrompt = buildPrompt(prompt, style);
        int n = Math.min(Math.max(count, 1), 4);

        ObjectNode requestBody = objectMapper.createObjectNode();
        requestBody.put("model", imageModel);
        requestBody.put("prompt", fullPrompt);
        requestBody.put("n", n);
        requestBody.put("size", imageSize);
        requestBody.put("response_format", "url");

        OkHttpClient client = buildClient();
        RequestBody body = RequestBody.create(
                objectMapper.writeValueAsBytes(requestBody),
                MediaType.parse("application/json")
        );

        Request request = new Request.Builder()
                .url(OPENAI_IMAGE_API)
                .addHeader("Authorization", "Bearer " + openAiApiKey)
                .addHeader("Content-Type", "application/json")
                .post(body)
                .build();

        try (Response response = client.newCall(request).execute()) {
            if (!response.isSuccessful()) {
                String errBody = response.body() != null ? response.body().string() : "no body";
                throw new IOException("OpenAI API 呼叫失敗 [" + response.code() + "]: " + errBody);
            }

            JsonNode root = objectMapper.readTree(response.body().string());
            JsonNode data = root.get("data");

            List<String> urls = new ArrayList<>();
            if (data != null && data.isArray()) {
                for (JsonNode item : data) {
                    urls.add(item.get("url").asText());
                }
            }
            return urls;
        }
    }

    /**
     * 下載圖片 URL 並回傳 bytes
     */
    public byte[] downloadImage(String imageUrl) throws IOException {
        OkHttpClient client = buildClient();
        Request request = new Request.Builder().url(imageUrl).get().build();

        try (Response response = client.newCall(request).execute()) {
            if (!response.isSuccessful() || response.body() == null) {
                throw new IOException("圖片下載失敗: " + imageUrl);
            }
            return response.body().bytes();
        }
    }

    private String buildPrompt(String userPrompt, String style) {
        // 加上 LINE 貼圖優化詞
        return String.format("%s, %s, transparent background, high quality, LINE sticker style, no text", 
                userPrompt, style);
    }
}
