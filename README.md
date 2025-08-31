# Employee Profile System

A modern employee profile management system built with Rails API, React, and PostgreSQL, demonstrating role-based access control and AI-powered features.

## Features

### Core Functionality
- **Role-based access control**: Manager, Employee, and Co-worker roles with different permissions
- **Employee profiles**: View and edit employee information based on permissions
- **Feedback system**: Leave feedback for colleagues with optional AI-powered text polishing
- **Absence requests**: Employees can request time off, managers can approve/reject

### Technical Highlights
- **JWT Authentication**: Secure token-based authentication
- **Docker containerization**: Full application stack in Docker
- **AI Integration**: HuggingFace API for feedback text improvement
- **Modern React**: Hooks, React Query, and Tailwind CSS
- **RESTful API**: Clean Rails API-only backend

## Quick Start

### Prerequisites
- Docker and Docker Compose installed
- Git

### Setup Instructions

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd newwork-assignment
   ```

2. **Set up environment variables** (optional)
   ```bash
   cp .env.example .env
   # Add your HuggingFace API key if you want AI feedback polishing
   ```

3. **Start the application**
   ```bash
   docker-compose up --build
   ```

   This will:
   - Start PostgreSQL database
   - Set up Rails backend with migrations and seed data
   - Start React frontend development server

4. **Access the application**
   - Frontend: http://localhost:5173
   - Backend API: http://localhost:3000

### Demo Accounts

| Role | Email | Password |
|------|-------|----------|
| Manager | john.manager@company.com | password123 |
| Employee | alice.dev@company.com | password123 |
| Employee | bob.engineer@company.com | password123 |

## Architecture Decisions

### Monorepo Structure
Chose a monorepo to simplify deployment and code review, with clear separation between frontend and backend services.

### Technology Stack
- **Rails API**: Mature, convention-over-configuration framework perfect for rapid API development
- **React + TypeScript**: Type safety and modern component architecture
- **PostgreSQL**: Robust relational database for complex relationships
- **Docker**: Consistent development environment and easy deployment

### Security & Authentication
- JWT tokens for stateless authentication
- Role-based permissions enforced at the API level
- Sensitive data (salary, phone) only visible to managers and profile owners

### AI Integration
- HuggingFace's free inference API for text polishing
- Graceful fallback if API is unavailable
- Optional feature that doesn't block core functionality

## API Endpoints

### Authentication
- `POST /api/v1/auth/login` - User login
- `POST /api/v1/auth/register` - User registration

### Employees
- `GET /api/v1/employees` - List all employees
- `GET /api/v1/employees/:id` - Get employee details
- `PATCH /api/v1/employees/:id` - Update employee (manager/owner only)
- `GET /api/v1/profile` - Get current user profile

### Feedback
- `GET /api/v1/employees/:id/feedbacks` - Get employee feedback
- `POST /api/v1/employees/:id/feedbacks` - Add feedback

### Absence Requests
- `GET /api/v1/employees/:id/absence_requests` - Get absence requests
- `POST /api/v1/employees/:id/absence_requests` - Create request
- `PATCH /api/v1/employees/:id/absence_requests/:request_id` - Update status

## Development

### Running without Docker

**Backend:**
```bash
cd backend
bundle install
rails db:create db:migrate db:seed
rails server
```

**Frontend:**
```bash
cd frontend
npm install
npm run dev
```

### Testing
```bash
# Backend tests
docker-compose exec backend rspec

# Frontend tests
docker-compose exec frontend npm test
```

## What I'd Improve with More Time

### Technical Improvements
1. **Comprehensive test coverage**: Unit, integration, and E2E tests
2. **Error handling**: Better error boundaries and user feedback
3. **Caching strategy**: Redis for API responses and session management
4. **Background jobs**: Sidekiq for async operations (notifications, reports)
5. **WebSocket support**: Real-time updates for feedback and approvals

### Feature Enhancements
1. **Advanced search and filtering**: Employee directory with filters
2. **Notification system**: Email/in-app notifications for requests and feedback
3. **Dashboard analytics**: Manager dashboard with team insights
4. **Bulk operations**: Approve multiple requests, export data
5. **Mobile responsiveness**: Fully responsive design for all devices

### Infrastructure
1. **Production configuration**: Separate Docker configs for dev/prod
2. **CI/CD pipeline**: Automated testing and deployment
3. **Monitoring**: Application performance monitoring and error tracking
4. **API documentation**: Swagger/OpenAPI specification
5. **Rate limiting**: Protect API endpoints from abuse

### Security
1. **Two-factor authentication**: Enhanced account security
2. **Audit logging**: Track all sensitive operations
3. **Password policies**: Enforce strong passwords
4. **Session management**: Refresh tokens and session expiry

## Notes

- The HuggingFace integration is optional. The app works without an API key.
- Seed data includes sample employees, feedback, and absence requests.
- The frontend uses Vite for fast development and hot module replacement.
- All timestamps are stored in UTC and converted in the frontend.

## License

This project was created as part of the NEWWORK technical assignment.