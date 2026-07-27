import { createClient } from '@supabase/supabase-js'

const supabaseUrl = 'https://vlvqfgxasdzfvgmwievb.supabase.co'
const supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZsdnFmZ3hhc2R6ZnZnbXdpZXZiIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODUxNTY0NDUsImV4cCI6MjEwMDczMjQ0NX0.olPKGO5lKYmo1vrCfpsgpXHquosbx4jHfj0FLJC7R8k'

export const supabase = createClient(supabaseUrl, supabaseAnonKey, {
  auth: {
    autoRefreshToken: true,
    persistSession: true,
    detectSessionInUrl: true,
  },
})