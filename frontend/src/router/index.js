import { createRouter, createWebHistory } from 'vue-router'
import HomeView    from '@/views/HomeView.vue'
import EditorView  from '@/views/EditorView.vue'
import GalleryView from '@/views/GalleryView.vue'

const router = createRouter({
  history: createWebHistory(),
  routes: [
    { path: '/',        name: 'home',    component: HomeView },
    { path: '/editor',  name: 'editor',  component: EditorView },
    { path: '/editor/:id', name: 'editor-id', component: EditorView },
    { path: '/gallery', name: 'gallery', component: GalleryView },
  ]
})

export default router
