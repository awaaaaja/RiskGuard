<script setup lang="ts">
import { onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '@/stores/auth'
import { initAuth } from '@/composables/useAuth'

const store = useAuthStore()
const router = useRouter()

onMounted(async () => {
  await initAuth()
  if (!store.isLoggedIn && router.currentRoute.value.name !== 'home') {
    router.replace({ name: 'home' })
  }
})
</script>

<template>
  <div
    v-if="store.loading"
    class="min-h-screen bg-slate-900 flex items-center justify-center"
  >
    <div class="flex flex-col items-center gap-3">
      <div class="w-8 h-8 border-2 border-emerald-400 border-t-transparent rounded-full animate-spin" />
      <p class="text-sm text-slate-400">Memuat...</p>
    </div>
  </div>
  <RouterView v-else />
</template>
