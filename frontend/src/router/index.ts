import { createRouter, createWebHistory } from 'vue-router'
import { useAuthStore } from '@/stores/auth'
import { authReady } from '@/composables/useAuth'

const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  routes: [
    {
      path: '/',
      name: 'home',
      component: () => import('@/views/LoginView.vue'),
    },
    {
      path: '/survey',
      name: 'survey',
      component: () => import('@/views/SurveyView.vue'),
      meta: { requiresAuth: true, role: 'responden' },
    },
    {
      path: '/dashboard',
      name: 'dashboard',
      component: () => import('@/views/DashboardView.vue'),
      meta: { requiresAuth: true, role: 'peneliti' },
    },
  ],
})

router.beforeEach(async (to, _from, next) => {
  await authReady

  const store = useAuthStore()

  if (store.isLoggedIn && to.name === 'home') {
    next({ name: store.isPeneliti ? 'dashboard' : 'survey' })
    return
  }

  if (to.meta.requiresAuth && !store.isLoggedIn) {
    next({ name: 'home' })
    return
  }

  if (to.meta.role === 'peneliti' && !store.isPeneliti) {
    next({ name: 'survey' })
    return
  }

  if (to.meta.role === 'responden' && !store.isResponden) {
    next({ name: 'dashboard' })
    return
  }

  next()
})

export default router
