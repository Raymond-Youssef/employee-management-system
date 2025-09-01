# Employee Management System

A comprehensive employee management system built with Rails API backend and React TypeScript frontend, featuring secure role-based access control and AI-powered feedback enhancement.

## 🚀 Features

### Core Functionality
- **Management Chain Authorization**: Hierarchical permissions based on organizational structure
- **Employee Profiles**: Comprehensive employee information with sensitive data protection
- **360° Feedback System**: Peer feedback with optional AI text polishing via HuggingFace
- **Absence Management**: Time-off requests with manager approval workflow
- **Manager Dashboard**: Tools for managing direct reports and pending requests

### Security & Authorization
- **JWT Authentication**: Stateless token-based security
- **Management Chain Logic**: Employees can view/edit data they manage or their own
- **Sensitive Data Protection**: Salary, phone, address restricted to authorized users
- **Backend-Driven Permissions**: Authorization logic enforced at API level

### Technical Architecture
- **Rails 8 API**: Modern backend with latest Rails features
- **React 18 + TypeScript**: Type-safe frontend with latest React patterns
- **TanStack Query v5**: Efficient data fetching and caching
- **jsonapi-serializer**: Standardized API responses
- **Docker Compose**: Containerized development environment
- **PostgreSQL**: Robust relational database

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

### 👤 Demo Accounts

Access the system with these pre-configured accounts:

| Role | Email | Password | Access Level |
|------|-------|----------|--------------|
| Manager | john.manager@company.com | password123 | Full access to direct reports |
| Employee | alice.dev@company.com | password123 | Own profile + feedback |
| Employee | bob.engineer@company.com | password123 | Own profile + feedback |

## 🏗️ Architecture & Design Decisions

### Management Chain Authorization
The system implements hierarchical permissions based on organizational structure:
- Users can view/edit their own data
- Managers can view/edit data for all subordinates (including indirect reports)
- Authorization is enforced at the backend API level
- Frontend receives a `show_sensitive_data` flag from the backend

### Technology Stack Rationale
- **Rails 8 API**: Latest Rails with modern conventions, excellent for rapid API development
- **React 18 + TypeScript**: Type safety, modern hooks, and component architecture
- **TanStack Query v5**: Superior data fetching, caching, and synchronization
- **jsonapi-serializer**: Standardized API responses with flexible attribute inclusion
- **PostgreSQL**: Robust relational database supporting complex hierarchical queries
- **Docker Compose**: Consistent development environment across all platforms

### Security Implementation
- **Stateless JWT Authentication**: Secure token-based auth without server-side sessions
- **Backend Authorization**: All permission checks performed server-side
- **Sensitive Data Protection**: Salary, phone, address conditionally serialized
- **Management Chain Validation**: Recursive hierarchy checks in User model

### AI Integration Strategy
- **HuggingFace Chat Completions API**: Modern endpoint for text enhancement
- **Graceful Degradation**: System fully functional without AI features
- **Environment-Based Configuration**: Optional API key setup via Docker environment

## 📡 API Endpoints

### Authentication
- `POST /api/v1/auth/login` - Authenticate user and return JWT token
- `POST /api/v1/auth/register` - Create new user account (if enabled)

### Employee Management
- `GET /api/v1/employees` - List all employees (basic info only)
- `GET /api/v1/employees/:id` - Get detailed employee profile (permission-based)
- `PATCH /api/v1/employees/:id` - Update employee data (self or manager only)
- `GET /api/v1/employees/current` - Get current user's full profile

### Feedback System
- `GET /api/v1/employees/:id/feedbacks` - List feedback for employee
- `POST /api/v1/employees/:id/feedbacks` - Create feedback (with optional AI polishing)

### Absence Management
- `GET /api/v1/employees/:id/absence_requests` - List absence requests (permission-based)
- `POST /api/v1/employees/:id/absence_requests` - Create absence request
- `PATCH /api/v1/employees/:id/absence_requests/:request_id` - Update request status (manager only)

### Health Check
- `GET /api/v1/health` - System health status

## 🛠️ Development

### Local Development (without Docker)

**Backend Setup:**
```bash
cd backend
bundle install
rails db:create db:migrate db:seed
rails server -p 3000
```

**Frontend Setup:**
```bash
cd frontend
npm install
npm run dev
```

### Testing & Quality

**Backend Tests:**
```bash
# Run all specs
docker-compose exec backend rspec

# Run specific test files
docker-compose exec backend rspec spec/controllers/
docker-compose exec backend rspec spec/models/
docker-compose exec backend rspec spec/services/
```

**Code Quality:**
```bash
# Rubocop linting
docker-compose exec backend rubocop

# Fix auto-correctable issues
docker-compose exec backend rubocop -A
```

### Database Management

**Access Rails Console:**
```bash
docker-compose exec backend rails console
```

**Reset Database:**
```bash
docker-compose exec backend rails db:reset
```

**Generate New Migration:**
```bash
docker-compose exec backend rails generate migration AddFieldToModel field:type
```

## 🚧 Future Improvements

### High-Priority Enhancements
- **Comprehensive Test Coverage**: Frontend unit tests, E2E testing with Cypress
- **Real-time Notifications**: WebSocket integration for instant feedback/approval alerts
- **Advanced Search & Filtering**: Employee directory with department, role, location filters
- **Bulk Operations**: Multi-select for approving requests, batch feedback submission
- **Mobile Optimization**: Touch-friendly UI and responsive design improvements

### Infrastructure & DevOps
- **Production Configuration**: Separate Docker configs, environment-specific settings
- **CI/CD Pipeline**: GitHub Actions for automated testing, building, and deployment
- **Performance Monitoring**: APM integration, error tracking, uptime monitoring
- **API Documentation**: OpenAPI/Swagger specification with interactive docs
- **Caching Layer**: Redis for session management and frequent query caching

### Security & Compliance
- **Audit Logging**: Complete activity tracking for sensitive data access
- **Two-Factor Authentication**: Enhanced account security with TOTP/SMS
- **Password Policies**: Complexity requirements, expiration, breach detection
- **Rate Limiting**: API endpoint protection against abuse and DoS attacks
- **Data Encryption**: At-rest encryption for sensitive employee information

### Business Features
- **Analytics Dashboard**: Manager insights, team performance metrics
- **Advanced Reporting**: Absence trends, feedback analytics, export capabilities
- **Integration APIs**: SSO with enterprise identity providers
- **Workflow Engine**: Custom approval chains, automated notifications
- **Document Management**: Attach files to feedback, absence request documentation

## 📋 Technical Notes

- **HuggingFace Integration**: Completely optional - system fully functional without API key
- **Database Seeding**: Includes realistic sample data with management hierarchy
- **Development Server**: Vite provides fast HMR and optimized development experience
- **Time Handling**: All timestamps stored in UTC, localized in frontend
- **Authorization**: Backend-driven permissions prevent client-side bypass attempts
- **API Standards**: Follows jsonapi.org specification for consistent response format

## 🏢 About

This project demonstrates modern full-stack development practices including:
- Clean architecture with clear separation of concerns
- Security-first approach with backend-enforced authorization
- Type-safe development with TypeScript throughout
- Container-first development for consistency
- AI integration with graceful degradation
- Comprehensive testing strategy (backend complete, frontend planned)

Built for the NEWWORK technical assignment, showcasing production-ready code patterns and architectural decisions.