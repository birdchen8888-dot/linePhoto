# LINE 貼圖產生器

一個可產生 LINE 貼圖的全端應用程式。

## 技術架構

| 層 | 技術 |
|---|---|
| 後端 | Java 21 + Spring Boot 3 + Maven |
| 前端（網頁）| Vue 3 + Vite + Pinia + Tailwind CSS |
| 前端（APP）| Flutter 3（Android / iOS 跨平台）|
| 資料庫 | PostgreSQL 16 |
| 容器 | Docker + Docker Compose |

---

## 功能列表

### 貼圖來源
- **上傳圖片**：上傳 JPG/PNG，自動裁切至 LINE 規格（370×320）
- **AI 生成**：輸入文字描述，呼叫 OpenAI DALL-E 3 生成圖片

### 後製 API
| 功能 | 方法 | 路由 |
|---|---|---|
| 加文字 | POST | `/api/stickers/process/text` |
| 加邊框 | POST | `/api/stickers/process/frame` |
| 套用濾鏡 | POST | `/api/stickers/process/filter` |
| 背景移除 | POST | `/api/stickers/{id}/process/remove-bg` |
| LINE 規格調整 | POST | `/api/stickers/{id}/process/resize` |
| 還原原始圖 | POST | `/api/stickers/{id}/reset` |
| AI 生成 | POST | `/api/stickers/ai/generate` |
| 上傳圖片 | POST | `/api/stickers/upload` |

---

## 快速啟動

### 1. 設定 API 金鑰

```bash
cp .env.example .env
# 編輯 .env 填入：
# OPENAI_API_KEY=sk-xxx       (OpenAI 金鑰，用於 AI 生成)
# REMOVEBG_API_KEY=xxx        (remove.bg 金鑰，用於背景移除)
```

> remove.bg 免費帳號每月有 50 次額度
> OpenAI 需建立付費方案

### 2. Docker Compose 啟動（推薦）

```bash
docker compose up -d
```

啟動後：
- 前端：http://localhost
- 後端 API：http://localhost:8080
- Swagger（v3 JSON）：http://localhost:8080/v3/api-docs

---

### 本機開發啟動

**後端（需要 JDK 21 + PostgreSQL）**

```bash
cd backend

# 先建立資料庫
# psql -U postgres -c "CREATE DATABASE linephoto;"

mvn spring-boot:run
# 後端服務啟動於 http://localhost:8080
```

**前端（網頁）**

```bash
cd frontend
npm install
npm run dev
# 前端開發伺服器啟動於 http://localhost:5173
```

**Flutter APP**

```bash
cd mobile
flutter pub get

# Android（需先啟動模擬器或連接實機）
flutter run

# 實機連接時，請修改 lib/services/api_service.dart 中的 _baseUrl
# 改成你電腦的區域網路 IP，例如 http://192.168.1.100:8080/api
```

---

## 環境需求

- JDK 21+
- Node.js 20+
- Flutter 3.19+ / Dart 3.2+ 
- PostgreSQL 16（或使用 Docker）
- Docker & Docker Compose（選用）

---

## LINE 貼圖規格說明

| 項目 | 規格 |
|---|---|
| 主圖尺寸 | 370 × 320 px |
| Tab 圖示 | 96 × 74 px |
| 格式 | PNG（APNG 支援動態）|
| 最大背景 | 透明或白色 |

---

## 專案結構

```
linePhoto/
├── backend/           # Java 21 + Spring Boot 3 + Maven
├── frontend/          # Vue 3 + Vite + Pinia + Tailwind CSS（網頁）
├── mobile/            # Flutter 3（Android / iOS APP）
│   └── lib/
│       ├── main.dart
│       ├── models/    # Sticker 資料模型
│       ├── services/  # API 呼叫（Dio）
│       ├── providers/ # 狀態管理（Provider）
│       ├── pages/     # 頁面（首頁、編輯器、貼圖庫）
│       └── widgets/   # Bottom Sheet 元件（文字/濾鏡/邊框）
├── docker-compose.yml
├── .env.example
└── README.md
```
