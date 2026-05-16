import { createRouter, createWebHistory, type RouteRecordRaw } from 'vue-router'

const routes: RouteRecordRaw[] = [
  { path: '/', redirect: '/chat' },
  { path: '/chat', component: () => import('@/features/chat/View.vue') },
  { path: '/playground', component: () => import('@/features/playground/View.vue') },
  { path: '/image', component: () => import('@/features/image/View.vue') },
  { path: '/library', component: () => import('@/features/library/View.vue') },
  { path: '/server', component: () => import('@/features/server/View.vue') },
  { path: '/settings', component: () => import('@/features/settings/View.vue') },
]

export default createRouter({
  history: createWebHistory(),
  routes,
})
