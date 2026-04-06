<template>
  <div class="max-w-7xl mx-auto px-4 py-8">
    <div class="flex items-center justify-between mb-6">
      <h2 class="text-2xl font-bold text-gray-800">我的貼圖庫</h2>
      <router-link to="/editor" class="btn-primary text-sm">+ 製作新貼圖</router-link>
    </div>

    <!-- 篩選 tab -->
    <div class="flex gap-2 mb-6">
      <button v-for="tab in filterTabs" :key="tab.key"
              class="px-4 py-1.5 rounded-full text-sm font-medium border transition-colors"
              :class="activeFilter === tab.key
                ? 'bg-line-green text-white border-line-green'
                : 'text-gray-500 border-gray-200 hover:border-gray-300'"
              @click="activeFilter = tab.key">
        {{ tab.label }}
      </button>
    </div>

    <!-- 載入中 -->
    <div v-if="loading" class="flex justify-center py-20">
      <div class="w-10 h-10 border-4 border-line-green border-t-transparent rounded-full animate-spin"></div>
    </div>

    <!-- 錯誤 -->
    <div v-else-if="error" class="card text-center text-red-500 py-12">
      {{ error }}
    </div>

    <!-- 空狀態 -->
    <div v-else-if="filteredStickers.length === 0" class="card text-center py-16">
      <p class="text-5xl mb-4">🎨</p>
      <p class="text-gray-400">尚無貼圖<br>快去製作第一張吧！</p>
      <router-link to="/editor" class="btn-primary mt-4 inline-block">開始製作</router-link>
    </div>

    <!-- 貼圖格 -->
    <div v-else class="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-4 lg:grid-cols-5 gap-4">
      <div v-for="sticker in filteredStickers" :key="sticker.id"
           class="group relative bg-white rounded-xl shadow-sm border border-gray-100 overflow-hidden hover:shadow-md transition-shadow">

        <!-- 圖片 -->
        <div class="aspect-[370/320] bg-gray-50 relative">
          <img :src="sticker.processedUrl" :alt="sticker.name"
               class="w-full h-full object-contain p-2" />
          <!-- 來源 badge -->
          <span class="absolute top-2 left-2 text-xs px-1.5 py-0.5 rounded-full font-medium"
                :class="sticker.source === 'AI'
                  ? 'bg-purple-100 text-purple-600'
                  : 'bg-blue-100 text-blue-600'">
            {{ sticker.source === 'AI' ? '🤖 AI' : '📤 上傳' }}
          </span>
        </div>

        <!-- 資訊 -->
        <div class="p-2 border-t border-gray-50">
          <p class="text-xs font-medium text-gray-700 truncate">{{ sticker.name }}</p>
          <p class="text-xs text-gray-400">{{ formatDate(sticker.createdAt) }}</p>
        </div>

        <!-- 懸停操作列 -->
        <div class="absolute inset-x-0 bottom-0 bg-white/95 border-t border-gray-100
                    flex items-center justify-around p-2 opacity-0 group-hover:opacity-100 transition-opacity">
          <button class="text-xs text-gray-500 hover:text-line-green transition-colors flex flex-col items-center"
                  @click="editSticker(sticker)">
            <span>✏️</span>
            <span>編輯</span>
          </button>
          <a :href="sticker.processedUrl" :download="`sticker_${sticker.id}.png`"
             class="text-xs text-gray-500 hover:text-blue-500 transition-colors flex flex-col items-center">
            <span>⬇️</span>
            <span>下載</span>
          </a>
          <button class="text-xs text-gray-500 hover:text-red-500 transition-colors flex flex-col items-center"
                  @click="confirmDelete(sticker)">
            <span>🗑</span>
            <span>刪除</span>
          </button>
        </div>
      </div>
    </div>

    <!-- 刪除確認 modal -->
    <div v-if="deleteTarget"
         class="fixed inset-0 bg-black/50 flex items-center justify-center z-50"
         @click.self="deleteTarget = null">
      <div class="bg-white rounded-xl p-6 max-w-sm w-full mx-4 shadow-xl">
        <h3 class="text-lg font-bold text-gray-800 mb-2">確認刪除</h3>
        <p class="text-gray-500 text-sm mb-4">確定要刪除「{{ deleteTarget.name }}」嗎？此操作無法復原。</p>
        <div class="flex gap-3 justify-end">
          <button class="btn-secondary text-sm" @click="deleteTarget = null">取消</button>
          <button class="btn-danger text-sm" @click="doDelete">刪除</button>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useStickerStore } from '@/stores/stickerStore'

const router = useRouter()
const store  = useStickerStore()

const activeFilter = ref('ALL')
const deleteTarget = ref(null)

const filterTabs = [
  { key: 'ALL',    label: '全部' },
  { key: 'UPLOAD', label: '📤 上傳' },
  { key: 'AI',     label: '🤖 AI 生成' },
]

const loading = computed(() => store.loading)
const error   = computed(() => store.error)

const filteredStickers = computed(() => {
  if (activeFilter.value === 'ALL') return store.stickers
  return store.stickers.filter(s => s.source === activeFilter.value)
})

onMounted(() => store.fetchAll())

function editSticker(sticker) {
  store.setCurrent(sticker)
  router.push({ name: 'editor-id', params: { id: sticker.id } })
}

function confirmDelete(sticker) {
  deleteTarget.value = sticker
}

async function doDelete() {
  if (!deleteTarget.value) return
  await store.deleteSticker(deleteTarget.value.id)
  deleteTarget.value = null
}

function formatDate(iso) {
  if (!iso) return ''
  const d = new Date(iso)
  return `${d.getMonth() + 1}/${d.getDate()} ${String(d.getHours()).padStart(2,'0')}:${String(d.getMinutes()).padStart(2,'0')}`
}
</script>
