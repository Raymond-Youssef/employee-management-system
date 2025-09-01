import axios from 'axios'
import { User, Feedback, AbsenceRequest, AuthResponse } from '../types'

const api = axios.create({
  baseURL: '/api/v1',
  headers: {
    'Content-Type': 'application/json',
  },
})

api.interceptors.request.use((config) => {
  const token = localStorage.getItem('token')
  if (token) {
    config.headers.Authorization = `Bearer ${token}`
  }
  return config
})

api.interceptors.response.use(
  (response) => response,
  (error) => {
    if (error.response?.status === 401) {
      localStorage.removeItem('token')
      window.location.href = '/login'
    }
    return Promise.reject(error)
  }
)

export const authService = {
  login: (email: string, password: string) =>
    api.post<AuthResponse>('/auth/login', { email, password }),
  register: (data: any) =>
    api.post<AuthResponse>('/auth/register', data),
}

export const employeeService = {
  getAll: () => api.get<User[]>('/employees'),
  getById: (id: number) => api.get<User>(`/employees/${id}`),
  getCurrent: () => api.get<User>('/profile'),
  update: (id: number, data: Partial<User>) =>
    api.patch<User>(`/employees/${id}`, data),
}

export const feedbackService = {
  getByEmployee: (employeeId: number) =>
    api.get<Feedback[]>(`/employees/${employeeId}/feedbacks`),
  create: (employeeId: number, content: string, polishWithAI: boolean = false) =>
    api.post<Feedback>(`/employees/${employeeId}/feedbacks`, {
      content,
      polish_with_ai: polishWithAI,
    }),
}

export const absenceService = {
  getByEmployee: (employeeId: number) =>
    api.get<AbsenceRequest[]>(`/employees/${employeeId}/absence_requests`),
  create: (employeeId: number, data: Omit<AbsenceRequest, 'id' | 'user_id' | 'status' | 'created_at' | 'updated_at'>) =>
    api.post<AbsenceRequest>(`/employees/${employeeId}/absence_requests`, data),
  updateStatus: (employeeId: number, requestId: number, status: string) =>
    api.patch<AbsenceRequest>(`/employees/${employeeId}/absence_requests/${requestId}`, { status }),
}