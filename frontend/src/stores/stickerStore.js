import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import { stickerApi } from '@/api/stickerApi'

export const useStickerStore = defineStore('sticker', () => {
  const stickers  = ref([])
  const current   = ref(null)
  const loading   = ref(false)
  const error     = ref(null)

  // ─── Getters ──────────────────────────────────
  const uploadedStickers = computed(() => stickers.value.filter(s => s.source === 'UPLOAD'))
  const aiStickers       = computed(() => stickers.value.filter(s => s.source === 'AI'))

  // ─── Actions ──────────────────────────────────
  async function fetchAll() {
    loading.value = true
    error.value   = null
    try {
      stickers.value = await stickerApi.getAll()
    } catch (e) {
      error.value = e.message
    } finally {
      loading.value = false
    }
  }

  async function fetchById(id) {
    loading.value = true
    error.value   = null
    try {
      current.value = await stickerApi.getById(id)
    } catch (e) {
      error.value = e.message
    } finally {
      loading.value = false
    }
  }

  async function uploadSticker(file, name) {
    loading.value = true
    error.value   = null
    try {
      const result  = await stickerApi.upload(file, name)
      current.value = result
      stickers.value.unshift(result)
      return result
    } catch (e) {
      error.value = e.message
      throw e
    } finally {
      loading.value = false
    }
  }

  async function generateAi(payload) {
    loading.value = true
    error.value   = null
    try {
      const results = await stickerApi.generateAi(payload)
      stickers.value.unshift(...results)
      if (results.length > 0) current.value = results[0]
      return results
    } catch (e) {
      error.value = e.message
      throw e
    } finally {
      loading.value = false
    }
  }

  async function runProcess(apiCall) {
    loading.value = true
    error.value   = null
    try {
      const result  = await apiCall()
      current.value = result
      // 更新清單中對應的貼圖
      const idx = stickers.value.findIndex(s => s.id === result.id)
      if (idx >= 0) stickers.value[idx] = result
      return result
    } catch (e) {
      error.value = e.message
      throw e
    } finally {
      loading.value = false
    }
  }

  const addText    = (payload) => runProcess(() => stickerApi.addText(payload))
  const addFrame   = (payload) => runProcess(() => stickerApi.addFrame(payload))
  const applyFilter= (payload) => runProcess(() => stickerApi.applyFilter(payload))
  const removeBg   = (id)      => runProcess(() => stickerApi.removeBg(id))
  const resize     = (id)      => runProcess(() => stickerApi.resize(id))
  const reset      = (id)      => runProcess(() => stickerApi.reset(id))

  async function deleteSticker(id) {
    loading.value = true
    try {
      await stickerApi.delete(id)
      stickers.value = stickers.value.filter(s => s.id !== id)
      if (current.value?.id === id) current.value = null
    } catch (e) {
      error.value = e.message
      throw e
    } finally {
      loading.value = false
    }
  }

  function setCurrent(sticker) {
    current.value = sticker
  }

  return {
    stickers, current, loading, error,
    uploadedStickers, aiStickers,
    fetchAll, fetchById, uploadSticker, generateAi,
    addText, addFrame, applyFilter, removeBg, resize, reset,
    deleteSticker, setCurrent
  }
})
