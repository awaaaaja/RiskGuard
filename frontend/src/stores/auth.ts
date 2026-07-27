import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import type { User, Session } from '@supabase/supabase-js'

export type UserRole = 'responden' | 'peneliti' | null

export const useAuthStore = defineStore('auth', () => {
  const user = ref<User | null>(null)
  const session = ref<Session | null>(null)
  const role = ref<UserRole>(null)
  const loading = ref(true)

  const isLoggedIn = computed(() => !!user.value)
  const isPeneliti = computed(() => role.value === 'peneliti')
  const isResponden = computed(() => role.value === 'responden')

  function setAuth(newUser: User | null, newSession: Session | null, newRole: UserRole) {
    user.value = newUser
    session.value = newSession
    role.value = newRole
    loading.value = false
  }

  function clearAuth() {
    user.value = null
    session.value = null
    role.value = null
    loading.value = false
  }

  return { user, session, role, loading, isLoggedIn, isPeneliti, isResponden, setAuth, clearAuth }
})
