import { useState } from 'react'
import { useParams } from 'react-router-dom'
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import { useAuth } from '../context/AuthContext'
import { employeeService, feedbackService, absenceService } from '../services/api'
import ProfileView from '../components/ProfileView'
import FeedbackSection from '../components/FeedbackSection'
import AbsenceRequestSection from '../components/AbsenceRequestSection'
import { isManager } from '../types'

const EmployeeProfilePage = () => {
  const { id } = useParams<{ id: string }>()
  const { user: currentUser } = useAuth()
  const queryClient = useQueryClient()
  const [activeTab, setActiveTab] = useState('profile')

  const { data: employee, isLoading } = useQuery({
    queryKey: ['employee', id],
    queryFn: () => employeeService.getById(Number(id!)).then(res => res.data),
    enabled: !!id
  })

  const { data: feedbacks } = useQuery({
    queryKey: ['feedbacks', id],
    queryFn: () => feedbackService.getByEmployee(Number(id!)).then(res => res.data),
    enabled: !!id
  })

  const { data: absenceRequests } = useQuery({
    queryKey: ['absenceRequests', id],
    queryFn: () => absenceService.getByEmployee(Number(id!)).then(res => res.data),
    enabled: Boolean(id && currentUser && (currentUser.id === Number(id) || isManager(currentUser)))
  })

  const createFeedbackMutation = useMutation({
    mutationFn: (data: { content: string; polishWithAI: boolean }) =>
      feedbackService.create(Number(id!), data.content, data.polishWithAI),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['feedbacks', id] })
    }
  })

  const createAbsenceRequestMutation = useMutation({
    mutationFn: (data: { start_date: string; end_date: string; reason: string }) =>
      absenceService.create(Number(id!), data),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['absenceRequests', id] })
    }
  })

  const updateAbsenceStatusMutation = useMutation({
    mutationFn: ({ requestId, status }: { requestId: number; status: string }) =>
      absenceService.updateStatus(Number(id!), requestId, status),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['absenceRequests', id] })
    }
  })

  if (isLoading) return (
    <div className="flex items-center justify-center min-h-64">
      <div className="text-center">
        <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-indigo-600 mx-auto"></div>
        <p className="mt-4 text-sm text-gray-600">Loading employee profile...</p>
      </div>
    </div>
  )
  
  if (!employee) return (
    <div className="rounded-md bg-yellow-50 p-4">
      <div className="text-center">
        <p className="text-sm text-yellow-800">Employee not found</p>
      </div>
    </div>
  )

  // Backend determines who can view sensitive data based on management chain
  const canViewSensitive = employee.show_sensitive_data || false
  
  // For editing, we use the same logic as viewing sensitive data
  // Backend handles authorization, so if user can view, they can edit
  const canEdit = canViewSensitive
  const isOwnProfile = Boolean(currentUser?.id === employee.id)
  const isCurrentUserManager = Boolean(currentUser && isManager(currentUser) && employee.manager_id === currentUser.id)

  const tabs = [
    { id: 'profile', name: 'Profile' },
    { id: 'feedback', name: 'Feedback' },
    ...(canViewSensitive ? [{ id: 'absence', name: 'Absence Requests' }] : [])
  ]

  return (
    <div className="px-4 py-6 sm:px-0">
      <div className="bg-white shadow overflow-hidden sm:rounded-lg">
        <div className="px-4 py-5 sm:px-6">
          <h3 className="text-lg leading-6 font-medium text-gray-900">
            {employee.full_name}
          </h3>
          <p className="mt-1 max-w-2xl text-sm text-gray-500">
            {employee.position} - {employee.department}
          </p>
        </div>

        <div className="border-b border-gray-200">
          <nav className="-mb-px flex space-x-8 px-6">
            {tabs.map((tab) => (
              <button
                key={tab.id}
                onClick={() => setActiveTab(tab.id)}
                className={`${
                  activeTab === tab.id
                    ? 'border-indigo-500 text-indigo-600'
                    : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
                } whitespace-nowrap py-4 px-1 border-b-2 font-medium text-sm`}
              >
                {tab.name}
              </button>
            ))}
          </nav>
        </div>

        <div className="px-4 py-5 sm:p-6">
          {activeTab === 'profile' && (
            <ProfileView 
              employee={employee} 
              canViewSensitive={canViewSensitive}
              canEdit={canEdit}
            />
          )}
          
          {activeTab === 'feedback' && (
            <FeedbackSection
              feedbacks={feedbacks || []}
              canAddFeedback={!isOwnProfile}
              onAddFeedback={(content, polishWithAI) => 
                createFeedbackMutation.mutate({ content, polishWithAI })
              }
            />
          )}
          
          {activeTab === 'absence' && canViewSensitive && (
            <AbsenceRequestSection
              requests={absenceRequests || []}
              canCreateRequest={isOwnProfile}
              canApproveRequests={isCurrentUserManager}
              onCreateRequest={createAbsenceRequestMutation.mutate}
              onUpdateStatus={(requestId, status) => 
                updateAbsenceStatusMutation.mutate({ requestId, status })
              }
            />
          )}
        </div>
      </div>
    </div>
  )
}

export default EmployeeProfilePage