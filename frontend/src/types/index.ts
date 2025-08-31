export interface User {
  id: number
  email: string
  first_name: string
  last_name: string
  full_name: string
  role: 'employee' | 'manager'
  department?: string
  position?: string
  phone?: string
  address?: string
  salary?: number
  hire_date?: string
  manager_id?: number
}

export interface Feedback {
  id: number
  content: string
  author_name: string
  author_id: number
  created_at: string
}

export interface AbsenceRequest {
  id: number
  start_date: string
  end_date: string
  reason: string
  status: 'pending' | 'approved' | 'rejected'
  created_at: string
}

export interface AuthResponse {
  token: string
  user: User
}