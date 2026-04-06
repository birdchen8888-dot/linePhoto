<template>
  <div class="max-w-7xl mx-auto px-4 py-8">
    <h2 class="text-2xl font-bold text-gray-800 mb-6">貼圖編輯器</h2>

    <div class="grid grid-cols-1 lg:grid-cols-3 gap-6">

      <!-- 左欄：圖片預覽 -->
      <div class="lg:col-span-1">
        <div class="card sticky top-4">
          <p class="panel-title">預覽（370 × 320）</p>

          <!-- 預覽區 -->
          <div class="relative bg-gray-100 rounded-lg overflow-hidden mb-4"
               style="aspect-ratio: 370/320;">
            <img v-if="current?.processedUrl"
                 :src="current.processedUrl"
                 :key="current.processedUrl"
                 class="w-full h-full object-contain"
                 alt="貼圖預覽" />
            <div v-else class="flex items-center justify-center w-full h-full text-gray-300 text-sm">
              尚未載入圖片
            </div>

            <!-- 載入遮罩 -->
            <div v-if="loading"
                 class="absolute inset-0 bg-white/70 flex items-center justify-center">
              <div class="w-8 h-8 border-4 border-line-green border-t-transparent rounded-full animate-spin"></div>
            </div>
          </div>

          <!-- 操作按鈕 -->
          <div v-if="current" class="flex gap-2 flex-wrap">
            <button class="btn-secondary text-xs flex-1" @click="resetSticker" :disabled="loading">
              🔄 還原
            </button>
            <a :href="current.processedUrl"
               :download="`sticker_${current.id}.png`"
               class="btn-primary text-xs flex-1 text-center">
              ⬇️ 下載
            </a>
          </div>

          <p v-if="error" class="mt-3 text-xs text-red-500">{{ error }}</p>
        </div>
      </div>

      <!-- 右欄：功能面板 -->
      <div class="lg:col-span-2 flex flex-col gap-4">

        <!-- 模式切換 -->
        <div class="flex gap-2 bg-white border border-gray-200 rounded-xl p-1">
          <button v-for="tab in tabs" :key="tab.key"
                  class="flex-1 py-2 rounded-lg text-sm font-medium transition-colors"
                  :class="activeTab === tab.key
                    ? 'bg-line-green text-white shadow-sm'
                    : 'text-gray-500 hover:text-gray-700'"
                  @click="activeTab = tab.key">
            {{ tab.label }}
          </button>
        </div>

        <!-- 上傳面板 -->
        <div v-if="activeTab === 'upload'" class="card">
          <p class="panel-title">📤 上傳圖片</p>
          <div class="border-2 border-dashed border-gray-200 rounded-xl p-8 text-center hover:border-line-green transition-colors"
               :class="{ 'border-line-green bg-green-50': isDragging }"
               @dragover.prevent="isDragging = true"
               @dragleave="isDragging = false"
               @drop.prevent="handleDrop">
            <div class="text-4xl mb-3">🖼</div>
            <p class="text-gray-500 text-sm mb-4">拖曳圖片到這裡，或點擊選擇</p>
            <input type="file" ref="fileInput" accept="image/*"
                   class="hidden" @change="handleFileSelect" />
            <button class="btn-secondary" @click="fileInput.click()">選擇圖片</button>
          </div>

          <div v-if="selectedFile" class="mt-4 flex items-center gap-3 p-3 bg-gray-50 rounded-lg">
            <span class="text-2xl">📄</span>
            <div class="flex-1 min-w-0">
              <p class="text-sm font-medium text-gray-700 truncate">{{ selectedFile.name }}</p>
              <p class="text-xs text-gray-400">{{ formatSize(selectedFile.size) }}</p>
            </div>
            <button class="btn-primary text-sm" @click="doUpload" :disabled="loading">
              上傳
            </button>
          </div>
        </div>

        <!-- AI 生成面板 -->
        <div v-if="activeTab === 'ai'" class="card">
          <p class="panel-title">🤖 AI 生成貼圖</p>
          <div class="space-y-4">
            <div>
              <label class="block text-xs text-gray-500 mb-1">描述（中英文皆可）</label>
              <textarea v-model="aiForm.prompt" rows="3"
                        placeholder="例如：一隻戴眼鏡的貓咪，開心地揮手"
                        class="w-full border border-gray-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-line-green resize-none" />
            </div>
            <div class="grid grid-cols-2 gap-4">
              <div>
                <label class="block text-xs text-gray-500 mb-1">風格</label>
                <select v-model="aiForm.style"
                        class="w-full border border-gray-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-line-green">
                  <option value="cute cartoon sticker">可愛卡通</option>
                  <option value="anime sticker">日系動漫</option>
                  <option value="pixel art sticker">像素風格</option>
                  <option value="watercolor sticker">水彩風格</option>
                  <option value="chibi style sticker">Q 版人物</option>
                </select>
              </div>
              <div>
                <label class="block text-xs text-gray-500 mb-1">產生數量</label>
                <select v-model.number="aiForm.count"
                        class="w-full border border-gray-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-line-green">
                  <option :value="1">1 張</option>
                  <option :value="2">2 張</option>
                  <option :value="3">3 張</option>
                  <option :value="4">4 張</option>
                </select>
              </div>
            </div>
            <button class="btn-primary w-full" @click="doGenerateAi"
                    :disabled="loading || !aiForm.prompt.trim()">
              {{ loading ? '生成中...' : '🚀 開始生成' }}
            </button>
          </div>
        </div>

        <!-- 後製功能（需要先有貼圖） -->
        <template v-if="current">

          <!-- 加文字 -->
          <div class="card">
            <p class="panel-title">✏️ 加文字</p>
            <div class="grid grid-cols-1 sm:grid-cols-2 gap-3">
              <div>
                <label class="block text-xs text-gray-500 mb-1">文字內容</label>
                <input v-model="textForm.text" type="text" placeholder="輸入文字"
                       class="input-field" />
              </div>
              <div>
                <label class="block text-xs text-gray-500 mb-1">字型大小</label>
                <input v-model.number="textForm.fontSize" type="number" min="12" max="120"
                       class="input-field" />
              </div>
              <div>
                <label class="block text-xs text-gray-500 mb-1">文字顏色</label>
                <input v-model="textForm.color" type="color" class="w-full h-9 rounded-lg cursor-pointer" />
              </div>
              <div>
                <label class="block text-xs text-gray-500 mb-1">描邊顏色</label>
                <input v-model="textForm.strokeColor" type="color" class="w-full h-9 rounded-lg cursor-pointer" />
              </div>
              <div>
                <label class="block text-xs text-gray-500 mb-1">X 位置 (%)</label>
                <input v-model.number="textForm.x" type="range" min="0" max="100" class="w-full" />
                <span class="text-xs text-gray-400">{{ textForm.x }}%</span>
              </div>
              <div>
                <label class="block text-xs text-gray-500 mb-1">Y 位置 (%)</label>
                <input v-model.number="textForm.y" type="range" min="5" max="100" class="w-full" />
                <span class="text-xs text-gray-400">{{ textForm.y }}%</span>
              </div>
              <div>
                <label class="block text-xs text-gray-500 mb-1">對齊方式</label>
                <select v-model="textForm.align" class="input-field">
                  <option value="LEFT">靠左</option>
                  <option value="CENTER">置中</option>
                  <option value="RIGHT">靠右</option>
                </select>
              </div>
              <div class="flex items-center gap-2 pt-4">
                <input v-model="textForm.bold" type="checkbox" id="chkBold" />
                <label for="chkBold" class="text-sm text-gray-600">粗體</label>
              </div>
            </div>
            <button class="btn-primary mt-4 w-full" @click="doAddText" :disabled="loading || !textForm.text">
              套用文字
            </button>
          </div>

          <!-- 邊框 -->
          <div class="card">
            <p class="panel-title">🖼 加邊框</p>
            <div class="grid grid-cols-2 gap-3">
              <div>
                <label class="block text-xs text-gray-500 mb-1">邊框顏色</label>
                <input v-model="frameForm.color" type="color" class="w-full h-9 rounded-lg cursor-pointer" />
              </div>
              <div>
                <label class="block text-xs text-gray-500 mb-1">邊框寬度 (px)</label>
                <input v-model.number="frameForm.width" type="number" min="1" max="40" class="input-field" />
              </div>
              <div class="col-span-2">
                <label class="block text-xs text-gray-500 mb-1">邊框樣式</label>
                <div class="flex gap-2">
                  <button v-for="s in ['SOLID','ROUNDED','SHADOW']" :key="s"
                          class="flex-1 py-1.5 text-xs rounded-lg border transition-colors"
                          :class="frameForm.style === s
                            ? 'border-line-green bg-green-50 text-line-green'
                            : 'border-gray-200 text-gray-500 hover:border-gray-300'"
                          @click="frameForm.style = s">
                    {{ s === 'SOLID' ? '實線' : s === 'ROUNDED' ? '圓角' : '陰影' }}
                  </button>
                </div>
              </div>
            </div>
            <button class="btn-primary mt-4 w-full" @click="doAddFrame" :disabled="loading">
              套用邊框
            </button>
          </div>

          <!-- 濾鏡 -->
          <div class="card">
            <p class="panel-title">🎨 濾鏡效果</p>
            <div class="grid grid-cols-3 gap-2 mb-3">
              <button v-for="f in filterOptions" :key="f.type"
                      class="py-2 rounded-lg text-xs border transition-colors"
                      :class="filterForm.filterType === f.type
                        ? 'border-line-green bg-green-50 text-line-green font-medium'
                        : 'border-gray-200 text-gray-500 hover:border-gray-300'"
                      @click="filterForm.filterType = f.type">
                {{ f.label }}
              </button>
            </div>
            <div v-if="['BRIGHTNESS','CONTRAST','BLUR'].includes(filterForm.filterType)">
              <label class="block text-xs text-gray-500 mb-1">強度 {{ filterForm.intensity }}</label>
              <input v-model.number="filterForm.intensity" type="range" min="0" max="100" class="w-full" />
            </div>
            <button class="btn-primary mt-3 w-full" @click="doApplyFilter" :disabled="loading">
              套用濾鏡
            </button>
          </div>

          <!-- 其他工具 -->
          <div class="card">
            <p class="panel-title">🛠 其他工具</p>
            <div class="grid grid-cols-1 sm:grid-cols-3 gap-3">
              <button class="btn-secondary" @click="doRemoveBg" :disabled="loading">
                ✂️ 背景移除
              </button>
              <button class="btn-secondary" @click="doResize" :disabled="loading">
                📐 LINE 規格調整
              </button>
              <button class="btn-secondary" @click="resetSticker" :disabled="loading">
                🔄 還原原始圖
              </button>
            </div>
          </div>

        </template>

        <div v-else-if="activeTab !== 'upload' && activeTab !== 'ai'"
             class="card text-center text-gray-400 py-8">
          請先上傳圖片或使用 AI 生成貼圖
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRoute } from 'vue-router'
import { useStickerStore } from '@/stores/stickerStore'

const route = useRoute()
const store = useStickerStore()

const activeTab    = ref(route.query?.mode === 'ai' ? 'ai' : 'upload')
const isDragging   = ref(false)
const selectedFile = ref(null)
const fileInput    = ref(null)

// 表單狀態
const aiForm    = ref({ prompt: '', style: 'cute cartoon sticker', count: 1 })
const textForm  = ref({ text: '', fontName: 'Arial', fontSize: 36, color: '#FFFFFF',
                        strokeColor: '#000000', strokeWidth: 2, x: 50, y: 85, align: 'CENTER', bold: false })
const frameForm = ref({ color: '#FFFFFF', width: 10, style: 'SOLID', cornerRadius: 20 })
const filterForm= ref({ filterType: 'GRAYSCALE', intensity: 50 })

const tabs = [
  { key: 'upload', label: '📤 上傳圖片' },
  { key: 'ai',     label: '🤖 AI 生成' },
  { key: 'edit',   label: '✏️ 後製編輯' },
]

const filterOptions = [
  { type: 'GRAYSCALE',  label: '⚫ 黑白' },
  { type: 'SEPIA',      label: '🟤 復古' },
  { type: 'BRIGHTNESS', label: '☀️ 亮度' },
  { type: 'CONTRAST',   label: '🔲 對比' },
  { type: 'BLUR',       label: '🌫 模糊' },
  { type: 'SHARPEN',    label: '🔍 銳化' },
]

// 代理 store 狀態
const current = computed(() => store.current)
const loading = computed(() => store.loading)
const error   = computed(() => store.error)

onMounted(() => {
  const id = route.params?.id
  if (id) store.fetchById(id)
})

function handleFileSelect(e) {
  selectedFile.value = e.target.files[0] || null
}
function handleDrop(e) {
  isDragging.value   = false
  selectedFile.value = e.dataTransfer.files[0] || null
}

async function doUpload() {
  if (!selectedFile.value) return
  await store.uploadSticker(selectedFile.value)
  selectedFile.value = null
  activeTab.value = 'edit'
}

async function doGenerateAi() {
  await store.generateAi(aiForm.value)
  activeTab.value = 'edit'
}

async function doAddText() {
  if (!current.value || !textForm.value.text) return
  await store.addText({ stickerId: current.value.id, ...textForm.value })
}

async function doAddFrame() {
  if (!current.value) return
  await store.addFrame({ stickerId: current.value.id, ...frameForm.value })
}

async function doApplyFilter() {
  if (!current.value) return
  await store.applyFilter({ stickerId: current.value.id, ...filterForm.value })
}

async function doRemoveBg() {
  if (!current.value) return
  await store.removeBg(current.value.id)
}

async function doResize() {
  if (!current.value) return
  await store.resize(current.value.id)
}

async function resetSticker() {
  if (!current.value) return
  await store.reset(current.value.id)
}

function formatSize(bytes) {
  if (bytes < 1024) return bytes + ' B'
  if (bytes < 1024 * 1024) return (bytes / 1024).toFixed(1) + ' KB'
  return (bytes / (1024 * 1024)).toFixed(1) + ' MB'
}
</script>

<style scoped>
.input-field {
  @apply w-full border border-gray-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-line-green;
}
</style>
