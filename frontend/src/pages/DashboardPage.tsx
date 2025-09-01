import { useAuth } from '../context/AuthContext'
import { Link } from 'react-router-dom'
import { isManager, getUserRole } from '../types'

const DashboardPage = () => {
  const { user } = useAuth()

  return (
    <div className="px-4 py-6 sm:px-0">
      <div className="bg-white overflow-hidden shadow rounded-lg">
        <div className="px-4 py-5 sm:p-6">
          <h3 className="text-lg leading-6 font-medium text-gray-900">
            Welcome back, {user?.first_name}!
          </h3>
          <div className="mt-5">
            <div className="rounded-md bg-gray-50 px-6 py-5 sm:flex sm:items-start sm:justify-between">
              <div className="sm:flex sm:items-start">
                <div className="mt-3 sm:mt-0">
                  <div className="text-sm font-medium text-gray-900">Your Profile</div>
                  <div className="mt-1 text-sm text-gray-600">
                    <p>Department: {user?.department || 'Not set'}</p>
                    <p>Position: {user?.position || 'Not set'}</p>
                    <p>Role: {user && getUserRole(user)}</p>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>

      <div className="mt-8 grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">
        <Link
          to={`/employees/${user?.id}`}
          className="relative rounded-lg border border-gray-300 bg-white px-6 py-5 shadow-sm flex items-center space-x-3 hover:border-gray-400 focus-within:ring-2 focus-within:ring-offset-2 focus-within:ring-indigo-500"
        >
          <div>
            <p className="text-sm font-medium text-gray-900">View My Profile</p>
            <p className="text-sm text-gray-500">See your complete profile and feedback</p>
          </div>
        </Link>

        <Link
          to="/employees"
          className="relative rounded-lg border border-gray-300 bg-white px-6 py-5 shadow-sm flex items-center space-x-3 hover:border-gray-400 focus-within:ring-2 focus-within:ring-offset-2 focus-within:ring-indigo-500"
        >
          <div>
            <p className="text-sm font-medium text-gray-900">Browse Employees</p>
            <p className="text-sm text-gray-500">View and manage employee profiles</p>
          </div>
        </Link>

        {user && isManager(user) && (
          <div className="relative rounded-lg border border-gray-300 bg-white px-6 py-5 shadow-sm flex items-center space-x-3">
            <div>
              <p className="text-sm font-medium text-gray-900">Manager Tools</p>
              <p className="text-sm text-gray-500">Approve requests and manage your team</p>
            </div>
          </div>
        )}
      </div>
    </div>
  )
}

export default DashboardPage