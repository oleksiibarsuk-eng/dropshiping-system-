import { createClient } from '@supabase/supabase-js'

const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL || ''
const supabaseAnonKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY || ''

if (!supabaseUrl || !supabaseAnonKey) {
  console.warn('⚠️ Supabase credentials not found. Please set NEXT_PUBLIC_SUPABASE_URL and NEXT_PUBLIC_SUPABASE_ANON_KEY in .env.local')
}

export const supabase = createClient(supabaseUrl, supabaseAnonKey)

// Types для базы данных
export interface Product {
  id: string
  title: string
  price: number
  source_url: string
  source_platform: 'ebay_de' | 'other'
  status: 'active' | 'draft' | 'sold'
  created_at: string
  updated_at: string
}

export interface Order {
  id: string
  product_id: string
  customer_email: string
  status: 'pending' | 'processing' | 'completed' | 'cancelled'
  total_amount: number
  created_at: string
}

export interface AgentLog {
  id: string
  agent_name: string
  action: string
  status: 'success' | 'error' | 'running'
  details: any
  created_at: string
}
