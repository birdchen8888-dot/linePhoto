package com.linephoto.service;

import lombok.extern.slf4j.Slf4j;
import okhttp3.*;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.io.File;
import java.io.IOException;
import java.util.concurrent.TimeUnit;

@Slf4j
@Service
public class BackgroundRemovalService {

    @Value("${external.removebg.api-key}")
    private String apiKey;

    @Value("${external.removebg.api-url}")
    private String apiUrl;

    private OkHttpClient buildClient() {
        return new OkHttpClient.Builder()
                .connectTimeout(30, TimeUnit.SECONDS)
                .readTimeout(60, TimeUnit.SECONDS)
                .build();
    }

    /**
     * 呼叫 remove.bg API 移除背景
     *
     * @param imagePath 本地圖片路徑
     * @return 去背後的 PNG 圖片 bytes
     */
    public byte[] removeBackground(String imagePath) throws IOException {
        OkHttpClient client = buildClient();

        RequestBody requestBody = new MultipartBody.Builder()
                .setType(MultipartBody.FORM)
                .addFormDataPart("image_file",
                        new File(imagePath).getName(),
                        RequestBody.create(new File(imagePath), MediaType.parse("image/*")))
                .addFormDataPart("size", "auto")
                .build();

        Request request = new Request.Builder()
                .url(apiUrl)
                .addHeader("X-Api-Key", apiKey)
                .post(requestBody)
                .build();

        try (Response response = client.newCall(request).execute()) {
            if (!response.isSuccessful() || response.body() == null) {
                String body = response.body() != null ? response.body().string() : "";
                throw new IOException("remove.bg API 失敗 [" + response.code() + "]: " + body);
            }
            return response.body().bytes();
        }
    }
}
