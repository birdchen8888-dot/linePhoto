import axios from 'axios'

const http = axios.create({
  baseURL: '/api',
  timeout: 60000
})

// 統一錯誤處理
http.interceptors.response.use(
  res => res.data,
  err => {
    const msg = err.response?.data?.error || err.message || '網路錯誤'
    return Promise.reject(new Error(msg))
  }
)

export const stickerApi = {
  /** 取得所有貼圖 */
  getAll: () => http.get('/stickers'),

  /** 取得單一貼圖 */
  getById: (id) => http.get(`/stickers/${id}`),

  /** 上傳圖片 */
  upload: (file, name) => {
    const form = new FormData()
    form.append('file', file)
    if (name) form.append('name', name)
    return http.post('/stickers/upload', form, {
      headers: { 'Content-Type': 'multipart/form-data' }
    })
  },

  /** AI 生成 */
  generateAi: (payload) => http.post('/stickers/ai/generate', payload),

  /** 加文字 */
  addText: (payload) => http.post('/stickers/process/text', payload),

  /** 加邊框 */
  addFrame: (payload) => http.post('/stickers/process/frame', payload),

  /** 套用濾鏡 */
  applyFilter: (payload) => http.post('/stickers/process/filter', payload),

  /** 背景移除 */
  removeBg: (id) => http.post(`/stickers/${id}/process/remove-bg`),

  /** 調整至 LINE 規格 */
  resize: (id) => http.post(`/stickers/${id}/process/resize`),

  /** 還原 */
  reset: (id) => http.post(`/stickers/${id}/reset`),

  /** 刪除 */
  delete: (id) => http.delete(`/stickers/${id}`)
}
