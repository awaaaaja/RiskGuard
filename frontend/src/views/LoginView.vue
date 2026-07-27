<script setup lang="ts">
import { useAuth } from '@/composables/useAuth'

const { signInWithGoogle } = useAuth()
</script>

<template>
  <div class="min-h-screen flex items-center justify-center bg-gradient-to-br from-emerald-950 via-slate-900 to-slate-800">
    <div class="w-full max-w-md mx-4">
      <div class="bg-white/5 backdrop-blur-xl rounded-2xl p-8 border border-white/10 shadow-2xl">
        <div class="text-center mb-8">
          <div class="w-16 h-16 mx-auto mb-4 rounded-full bg-gradient-to-br from-emerald-400 to-teal-300 flex items-center justify-center">
            <svg class="w-8 h-8 text-slate-900" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m5.618-4.016A11.955 11.955 0 0112 2.944a11.955 11.955 0 01-8.618 3.04A12.02 12.02 0 003 9c0 5.591 3.824 10.29 9 11.622 5.176-1.332 9-6.03 9-11.622 0-1.042-.133-2.052-.382-3.016z" />
            </svg>
          </div>
          <h1 class="text-2xl font-bold text-white">RiskGuard Dosen</h1>
          <p class="mt-2 text-sm text-slate-400">Sistem Riset &amp; Prediksi Risiko Obesitas Sentral</p>
        </div>

        <div class="mb-6 p-4 rounded-xl bg-white/5 border border-white/5">
          <p class="text-xs text-slate-400 leading-relaxed">
            Login diperlukan untuk:
          </p>
          <ul class="mt-2 space-y-1.5">
            <li class="text-xs text-slate-400 flex items-start gap-2">
              <span class="text-emerald-400 mt-0.5">•</span>
              Menyimpan progres pengisian kuesioner secara aman
            </li>
            <li class="text-xs text-slate-400 flex items-start gap-2">
              <span class="text-emerald-400 mt-0.5">•</span>
              Menjamin setiap responden hanya mengisi satu kali
            </li>
            <li class="text-xs text-slate-400 flex items-start gap-2">
              <span class="text-emerald-400 mt-0.5">•</span>
              Transparansi data riset — data Anda hanya digunakan untuk keperluan penelitian
            </li>
            <li class="text-xs text-slate-400 flex items-start gap-2">
              <span class="text-emerald-400 mt-0.5">•</span>
              Peneliti dapat mengakses dashboard analisis setelah verifikasi
            </li>
          </ul>
        </div>

        <button
          @click="signInWithGoogle"
          class="w-full flex items-center justify-center gap-3 px-6 py-3 rounded-xl bg-white hover:bg-slate-100 text-slate-800 font-medium transition-all duration-200 shadow-lg hover:shadow-xl active:scale-[0.98]"
        >
          <svg class="w-5 h-5" viewBox="0 0 24 24">
            <path fill="#4285F4" d="M22.56 12.25c0-.78-.07-1.53-.2-2.25H12v4.26h5.92a5.06 5.06 0 01-2.2 3.32v2.77h3.57c2.08-1.92 3.28-4.74 3.28-8.1z"/>
            <path fill="#34A853" d="M12 23c2.97 0 5.46-.98 7.28-2.66l-3.57-2.77c-.98.66-2.23 1.06-3.71 1.06-2.86 0-5.29-1.93-6.16-4.53H2.18v2.84C3.99 20.53 7.7 23 12 23z"/>
            <path fill="#FBBC05" d="M5.84 14.09c-.22-.66-.35-1.36-.35-2.09s.13-1.43.35-2.09V7.07H2.18C1.43 8.55 1 10.22 1 12s.43 3.45 1.18 4.93l2.85-2.22.81-.62z"/>
            <path fill="#EA4335" d="M12 5.38c1.62 0 3.06.56 4.21 1.64l3.15-3.15C17.45 2.09 14.97 1 12 1 7.7 1 3.99 3.47 2.18 7.07l3.66 2.84c.87-2.6 3.3-4.53 6.16-4.53z"/>
          </svg>
          Login dengan Google
        </button>

        <p class="mt-4 text-center text-xs text-slate-500">
          Dengan login, Anda menyetujui penggunaan data Anda untuk keperluan riset ini.
        </p>
      </div>
    </div>
  </div>
</template>
