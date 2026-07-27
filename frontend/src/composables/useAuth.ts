import { supabase } from '@/lib/supabase'
import { useAuthStore } from '@/stores/auth'
import type { User } from '@supabase/supabase-js'

let initCalled = false

export function useAuth() {
  const store = useAuthStore()

  async function signInWithGoogle() {
    const { error } = await supabase.auth.signInWithOAuth({
      provider: 'google',
      options: {
        redirectTo: window.location.origin + '/',
      },
    })
    if (error) throw error
  }

  async function signOut() {
    const { error } = await supabase.auth.signOut()
    if (error) throw error
    store.clearAuth()
  }

  async function resolveRole(user: User) {
    const { data: peneliti } = await supabase
      .from('peneliti')
      .select('id')
      .eq('user_id', user.id)
      .maybeSingle()

    if (peneliti) {
      store.setAuth(user, null, 'peneliti')
      return
    }

    const { data: existing } = await supabase
      .from('responden')
      .select('id')
      .eq('user_id', user.id)
      .maybeSingle()

    if (existing) {
      store.setAuth(user, null, 'responden')
      return
    }

    const { error } = await supabase.from('responden').insert({
      user_id: user.id,
      google_account_id: user.email || user.id,
      nama: user.user_metadata?.full_name || '',
    })

    if (error) console.error('Gagal membuat record responden:', error)

    store.setAuth(user, null, 'responden')
  }

  return { signInWithGoogle, signOut, resolveRole }
}

export let authReady: Promise<void>
let resolveAuthReady: () => void

authReady = new Promise((resolve) => {
  resolveAuthReady = resolve
})

export async function initAuth() {
  if (initCalled) return
  initCalled = true

  const store = useAuthStore()

  supabase.auth.onAuthStateChange((_event, session) => {
    if (session?.user) {
      useAuth().resolveRole(session.user)
      store.session = session
    }
  })

  const { data: { session } } = await supabase.auth.getSession()

  if (session?.user) {
    await useAuth().resolveRole(session.user)
    store.session = session
  } else {
    store.clearAuth()
  }

  resolveAuthReady()
}
