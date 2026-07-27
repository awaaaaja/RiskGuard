<script setup lang="ts">
import { useAuthStore } from '@/stores/auth'
import { useAuth } from '@/composables/useAuth'

const store = useAuthStore()
const { signOut } = useAuth()
</script>

<template>
  <div class="min-h-screen bg-slate-900">
    <header class="border-b border-white/10 px-6 py-3 flex items-center justify-between">
      <div class="flex items-center gap-3">
        <div class="w-8 h-8 rounded-full bg-gradient-to-br from-emerald-400 to-teal-300 flex items-center justify-center">
          <svg class="w-4 h-4 text-slate-900" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m5.618-4.016A11.955 11.955 0 0112 2.944a11.955 11.955 0 01-8.618 3.04A12.02 12.02 0 003 9c0 5.591 3.824 10.29 9 11.622 5.176-1.332 9-6.03 9-11.622 0-1.042-.133-2.052-.382-3.016z" />
          </svg>
        </div>
        <span class="text-sm font-medium text-white">RiskGuard — Peneliti</span>
      </div>
      <div class="flex items-center gap-3">
        <span class="text-xs text-emerald-400 px-2 py-0.5 rounded-full bg-emerald-400/10 border border-emerald-400/20">
          Peneliti
        </span>
        <span class="text-xs text-slate-400">{{ store.user?.email }}</span>
        <button
          @click="signOut"
          class="text-xs text-slate-500 hover:text-white transition-colors px-3 py-1.5 rounded-lg border border-white/10 hover:border-white/20"
        >
          Keluar
        </button>
      </div>
    </header>

    <main class="max-w-6xl mx-auto px-4 py-12">
      <div class="text-center">
        <h1 class="text-2xl font-bold text-white">Dashboard Peneliti</h1>
        <p class="mt-2 text-sm text-slate-400">Analisis dan dashboard akan tersedia di sini.</p>
      </div>
    </main>
  </div>
</template>
