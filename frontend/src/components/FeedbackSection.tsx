import { useState } from 'react'
import { Feedback } from '../types'
import { format } from 'date-fns'

interface FeedbackSectionProps {
  feedbacks: Feedback[]
  canAddFeedback: boolean
  onAddFeedback: (content: string, polishWithAI: boolean) => void
}

const FeedbackSection: React.FC<FeedbackSectionProps> = ({ 
  feedbacks, 
  canAddFeedback, 
  onAddFeedback 
}) => {
  const [showForm, setShowForm] = useState(false)
  const [content, setContent] = useState('')
  const [polishWithAI, setPolishWithAI] = useState(false)

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault()
    if (content.trim()) {
      onAddFeedback(content, polishWithAI)
      setContent('')
      setShowForm(false)
      setPolishWithAI(false)
    }
  }

  return (
    <div>
      {canAddFeedback && (
        <div className="mb-6">
          {!showForm ? (
            <button
              onClick={() => setShowForm(true)}
              className="inline-flex items-center px-4 py-2 border border-transparent text-sm font-medium rounded-md shadow-sm text-white bg-indigo-600 hover:bg-indigo-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-indigo-500"
            >
              Add Feedback
            </button>
          ) : (
            <form onSubmit={handleSubmit} className="space-y-4">
              <div>
                <label htmlFor="feedback" className="block text-sm font-medium text-gray-700">
                  Your Feedback
                </label>
                <textarea
                  id="feedback"
                  rows={4}
                  value={content}
                  onChange={(e) => setContent(e.target.value)}
                  className="mt-1 block w-full rounded-md border-gray-300 shadow-sm focus:border-indigo-500 focus:ring-indigo-500 sm:text-sm"
                  placeholder="Write your feedback here..."
                />
              </div>
              
              <div className="flex items-center">
                <input
                  id="polish-ai"
                  type="checkbox"
                  checked={polishWithAI}
                  onChange={(e) => setPolishWithAI(e.target.checked)}
                  className="h-4 w-4 rounded border-gray-300 text-indigo-600 focus:ring-indigo-500"
                />
                <label htmlFor="polish-ai" className="ml-2 block text-sm text-gray-900">
                  Polish with AI (improve grammar and clarity)
                </label>
              </div>
              
              <div className="flex space-x-3">
                <button
                  type="submit"
                  className="inline-flex justify-center rounded-md border border-transparent bg-indigo-600 py-2 px-4 text-sm font-medium text-white shadow-sm hover:bg-indigo-700 focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:ring-offset-2"
                >
                  Submit Feedback
                </button>
                <button
                  type="button"
                  onClick={() => {
                    setShowForm(false)
                    setContent('')
                    setPolishWithAI(false)
                  }}
                  className="inline-flex justify-center rounded-md border border-gray-300 bg-white py-2 px-4 text-sm font-medium text-gray-700 shadow-sm hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:ring-offset-2"
                >
                  Cancel
                </button>
              </div>
            </form>
          )}
        </div>
      )}

      <div className="space-y-4">
        <h3 className="text-lg font-medium text-gray-900">Feedback History</h3>
        {feedbacks.length === 0 ? (
          <p className="text-sm text-gray-500">No feedback yet</p>
        ) : (
          <div className="space-y-4">
            {feedbacks.map((feedback) => (
              <div key={feedback.id} className="bg-gray-50 rounded-lg p-4">
                <div className="flex justify-between items-start">
                  <div>
                    <p className="text-sm font-medium text-gray-900">{feedback.author.full_name}</p>
                    <p className="text-sm text-gray-500">
                      {format(new Date(feedback.created_at), 'MMM d, yyyy')}
                    </p>
                  </div>
                </div>
                <p className="mt-2 text-sm text-gray-700">{feedback.content}</p>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  )
}

export default FeedbackSection