import { createRouter, createWebHistory } from 'vue-router'

import WorkspaceView from '@/views/WorkspaceView.vue'

const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  routes: [
    { path: '/', redirect: '/dashboard' },
    { path: '/dashboard', name: 'dashboard', component: WorkspaceView },
    { path: '/documents', name: 'documents', component: WorkspaceView },
    { path: '/ingest', name: 'ingest', component: WorkspaceView },
    { path: '/chunks', name: 'chunks', component: WorkspaceView },
    { path: '/retrieval', name: 'retrieval', component: WorkspaceView },
    { path: '/chat', name: 'chat', component: WorkspaceView },
  ],
})

export default router
