<template>
  <div class="max-w-5xl mx-auto px-4 py-12">
    <!-- Hero -->
    <div class="text-center mb-12">
      <h1 class="text-4xl font-bold text-gray-800 mb-4">LINE 貼圖產生器</h1>
      <p class="text-gray-500 text-lg">上傳圖片後製，或用 AI 一鍵生成專屬 LINE 貼圖</p>
    </div>

    <!-- 功能卡片 -->
    <div class="grid grid-cols-1 md:grid-cols-2 gap-8 mb-12">
      <!-- 上傳後製 -->
      <div class="card flex flex-col items-center text-center hover:shadow-md transition-shadow cursor-pointer"
           @click="$router.push('/editor')">
        <div class="text-6xl mb-4">📤</div>
        <h2 class="text-xl font-bold text-gray-800 mb-2">上傳圖片後製</h2>
        <p class="text-gray-500 text-sm mb-4">
          上傳你的照片，加文字、調濾鏡、加邊框、移除背景，自動裁切成 LINE 規格（370×320）
        </p>
        <router-link to="/editor" class="btn-primary mt-auto">開始製作</router-link>
      </div>

      <!-- AI 生成 -->
      <div class="card flex flex-col items-center text-center hover:shadow-md transition-shadow cursor-pointer"
           @click="goToAiEditor">
        <div class="text-6xl mb-4">🤖</div>
        <h2 class="text-xl font-bold text-gray-800 mb-2">AI 生成貼圖</h2>
        <p class="text-gray-500 text-sm mb-4">
          輸入一段描述，讓 AI（DALL-E）自動生成可愛的 LINE 貼圖，再進行後製調整
        </p>
        <button class="btn-primary mt-auto" @click.stop="goToAiEditor">AI 生成</button>
      </div>
    </div>

    <!-- 後製功能一覽 -->
    <div class="card">
      <h3 class="text-lg font-bold text-gray-800 mb-6 text-center">✨ 豐富後製功能</h3>
      <div class="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-6 gap-4">
        <div v-for="feat in features" :key="feat.title"
             class="flex flex-col items-center text-center p-3 bg-gray-50 rounded-xl">
          <span class="text-3xl mb-2">{{ feat.icon }}</span>
          <span class="text-xs font-medium text-gray-600">{{ feat.title }}</span>
        </div>
      </div>
    </div>

    <!-- 快速前往圖庫 -->
    <div class="text-center mt-10">
      <p class="text-gray-400 text-sm mb-2">已有貼圖？</p>
      <router-link to="/gallery" class="btn-secondary">查看我的貼圖庫</router-link>
    </div>
  </div>
</template>

<script setup>
import { useRouter } from 'vue-router'

const router = useRouter()

const features = [
  { icon: '✏️', title: '加文字' },
  { icon: '🖼', title: '加邊框' },
  { icon: '🎨', title: '濾鏡效果' },
  { icon: '✂️', title: '背景移除' },
  { icon: '📐', title: 'LINE 規格' },
  { icon: '🖼️', title: '貼紙疊圖' },
]

function goToAiEditor() {
  router.push({ path: '/editor', query: { mode: 'ai' } })
}
</script>
