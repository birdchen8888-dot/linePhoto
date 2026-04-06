<template>
  <div class="min-h-screen flex flex-col">
    <!-- 頂部導覽列 -->
    <nav class="bg-line-green shadow-md">
      <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div class="flex items-center justify-between h-16">
          <div class="flex items-center gap-2">
            <span class="text-white text-2xl">🎨</span>
            <span class="text-white font-bold text-xl">LINE 貼圖產生器</span>
          </div>
          <div class="flex items-center gap-1">
            <router-link
              v-for="item in navItems"
              :key="item.to"
              :to="item.to"
              class="text-white/80 hover:text-white hover:bg-white/20 px-3 py-2 rounded-md text-sm font-medium transition-colors"
              active-class="bg-white/20 text-white"
            >
              {{ item.label }}
            </router-link>
          </div>
        </div>
      </div>
    </nav>

    <!-- 主要內容區 -->
    <main class="flex-1">
      <router-view />
    </main>

    <!-- 底部 -->
    <footer class="bg-white border-t border-gray-100 py-4 text-center text-sm text-gray-400">
      LINE 貼圖產生器 &copy; {{ new Date().getFullYear() }} — LINE 貼圖規格：370×320 px
    </footer>
  </div>
</template>

<script setup>
const navItems = [
  { to: '/',        label: '🏠 首頁' },
  { to: '/editor',  label: '✏️ 編輯器' },
  { to: '/gallery', label: '🖼 我的貼圖' },
]
</script>
