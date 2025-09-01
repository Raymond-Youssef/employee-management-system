import { useState } from 'react'
import { useQuery } from '@tanstack/react-query'
import { Link } from 'react-router-dom'
import { employeeService, absenceService } from '../services/api'
import { format } from 'date-fns'

interface ManagerToolsProps {
  managerId: number
}

const ManagerTools: React.FC<ManagerToolsProps> = ({ managerId }) => {
  const [showDetails, setShowDetails] = useState(false)

  // Get all employees to filter direct reports
  const { data: allEmployees } = useQuery({
    queryKey: ['employees'],
    queryFn: () => employeeService.getAll().then(res => res.data)
  })

  // Find direct reports
  const directReports = allEmployees?.filter(emp => emp.manager_id === managerId) || []

  // Get pending absence requests from direct reports
  const { data: pendingRequests, isLoading } = useQuery({
    queryKey: ['manager-pending-requests', managerId],
    queryFn: async () => {
      if (!directReports.length) return []
      
      const allRequests = await Promise.all(
        directReports.map(emp => 
          absenceService.getByEmployee(emp.id).then(res => 
            res.data.map(req => ({ ...req, employee: emp }))
          ).catch(() => [])
        )
      )
      
      return allRequests
        .flat()
        .filter(req => req.status === 'pending')
        .sort((a, b) => new Date(a.start_date).getTime() - new Date(b.start_date).getTime())
    },
    enabled: directReports.length > 0
  })

  if (!showDetails) {
    return (
      <div 
        onClick={() => setShowDetails(true)}
        className="relative rounded-lg border border-gray-300 bg-white px-6 py-5 shadow-sm flex items-center space-x-3 hover:border-gray-400 focus-within:ring-2 focus-within:ring-offset-2 focus-within:ring-indigo-500 cursor-pointer"
      >
        <div className="flex-1">
          <p className="text-sm font-medium text-gray-900">Manager Tools</p>
          <div className="mt-1 flex items-center space-x-4 text-sm text-gray-500">
            <span>{directReports.length} direct reports</span>
            {!isLoading && pendingRequests && (
              <span className="flex items-center">
                <div className={`w-2 h-2 rounded-full mr-1 ${pendingRequests.length > 0 ? 'bg-yellow-400' : 'bg-green-400'}`}></div>
                {pendingRequests.length} pending requests
              </span>
            )}
          </div>
        </div>
        <svg className="h-5 w-5 text-gray-400" fill="none" viewBox="0 0 24 24" stroke="currentColor">
          <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M9 5l7 7-7 7" />
        </svg>
      </div>
    )
  }

  return (
    <div className="lg:col-span-2 bg-white rounded-lg border border-gray-300 shadow-sm">
      <div className="px-6 py-4 border-b border-gray-200 flex items-center justify-between">
        <h3 className="text-lg font-medium text-gray-900">Manager Tools</h3>
        <button
          onClick={() => setShowDetails(false)}
          className="text-gray-400 hover:text-gray-600"
        >
          <svg className="h-5 w-5" fill="none" viewBox="0 0 24 24" stroke="currentColor">
            <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M6 18L18 6M6 6l12 12" />
          </svg>
        </button>
      </div>

      <div className="p-6 space-y-6">
        {/* Team Overview */}
        <div>
          <h4 className="text-sm font-medium text-gray-900 mb-3">Your Team ({directReports.length})</h4>
          <div className="space-y-2">
            {directReports.slice(0, 3).map(employee => (
              <Link
                key={employee.id}
                to={`/employees/${employee.id}`}
                className="flex items-center space-x-3 p-2 rounded-md hover:bg-gray-50"
              >
                <div className="flex-1">
                  <p className="text-sm font-medium text-gray-900">{employee.full_name}</p>
                  <p className="text-sm text-gray-500">{employee.position}</p>
                </div>
                <svg className="h-4 w-4 text-gray-400" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M9 5l7 7-7 7" />
                </svg>
              </Link>
            ))}
            {directReports.length > 3 && (
              <Link
                to="/employees"
                className="text-sm text-indigo-600 hover:text-indigo-800 block pt-2"
              >
                View all {directReports.length} team members →
              </Link>
            )}
          </div>
        </div>

        {/* Pending Requests */}
        <div>
          <h4 className="text-sm font-medium text-gray-900 mb-3">
            Pending Approval Requests ({isLoading ? '...' : pendingRequests?.length || 0})
          </h4>
          {isLoading ? (
            <div className="text-sm text-gray-500">Loading requests...</div>
          ) : !pendingRequests?.length ? (
            <div className="text-sm text-gray-500">No pending requests</div>
          ) : (
            <div className="space-y-2">
              {pendingRequests.slice(0, 3).map(request => (
                <Link
                  key={request.id}
                  to={`/employees/${request.user_id}`}
                  className="flex items-center justify-between p-3 rounded-md border border-yellow-200 bg-yellow-50 hover:bg-yellow-100"
                >
                  <div>
                    <p className="text-sm font-medium text-gray-900">{request.employee.full_name}</p>
                    <p className="text-sm text-gray-600">
                      {format(new Date(request.start_date), 'MMM d')} - {format(new Date(request.end_date), 'MMM d')}
                    </p>
                    {request.reason && (
                      <p className="text-sm text-gray-500 mt-1">{request.reason}</p>
                    )}
                  </div>
                  <div className="flex items-center space-x-1">
                    <span className="inline-flex items-center px-2 py-1 rounded-full text-xs font-medium bg-yellow-100 text-yellow-800">
                      Pending
                    </span>
                    <svg className="h-4 w-4 text-gray-400" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                      <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M9 5l7 7-7 7" />
                    </svg>
                  </div>
                </Link>
              ))}
            </div>
          )}
        </div>

        {/* Quick Actions */}
        <div>
          <h4 className="text-sm font-medium text-gray-900 mb-3">Quick Actions</h4>
          <div className="flex flex-wrap gap-2">
            <Link
              to="/employees"
              className="inline-flex items-center px-3 py-2 border border-gray-300 shadow-sm text-sm leading-4 font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-indigo-500"
            >
              View All Employees
            </Link>
          </div>
        </div>
      </div>
    </div>
  )
}

export default ManagerTools