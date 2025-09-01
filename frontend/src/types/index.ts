export interface User {
  id: number
  email: string
  first_name: string
  last_name: string
  full_name: string
  department?: string
  position?: string
  phone?: string
  address?: string
  salary?: number
  hire_date?: string
  manager_id?: number
  // Helper property to determine if user is a manager
  // This would need to be computed by the backend or frontend
  is_manager?: boolean
}

// Helper function to determine if a user is a manager
// This is a placeholder - the actual logic should come from the backend
export const isManager = (user: User): boolean => {
  return user.is_manager === true
}

export const getUserRole = (user: User): string => {
  return isManager(user) ? 'Manager' : 'Employee'
}

export interface Feedback {
  id: number
  content: string
  author: {
    id: number
    email: string
    first_name: string
    last_name: string
    full_name: string
  }
  employee: {
    id: number
    email: string
    first_name: string
    last_name: string
    full_name: string
  }
  created_at: string
  updated_at: string
}

export interface AbsenceRequest {
  id: number
  user_id: number
  start_date: string
  end_date: string
  reason?: string
  status: 'pending' | 'approved' | 'rejected'
  created_at: string
  updated_at: string
}

export interface AuthResponse {
  token: string
  user: User
}