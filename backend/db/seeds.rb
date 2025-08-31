# Create managers
manager1 = User.create!(
  email: 'john.manager@company.com',
  password: 'password123',
  first_name: 'John',
  last_name: 'Manager',
  role: 'manager',
  department: 'Engineering',
  position: 'Engineering Manager',
  phone: '555-0101',
  address: '123 Manager St, City, State 12345',
  salary: 120000,
  hire_date: 2.years.ago
)

manager2 = User.create!(
  email: 'sarah.lead@company.com',
  password: 'password123',
  first_name: 'Sarah',
  last_name: 'Lead',
  role: 'manager',
  department: 'Product',
  position: 'Product Manager',
  phone: '555-0102',
  address: '456 Lead Ave, City, State 12345',
  salary: 110000,
  hire_date: 3.years.ago
)

# Create employees
employee1 = User.create!(
  email: 'alice.dev@company.com',
  password: 'password123',
  first_name: 'Alice',
  last_name: 'Developer',
  role: 'employee',
  department: 'Engineering',
  position: 'Senior Developer',
  phone: '555-0201',
  address: '789 Dev Lane, City, State 12345',
  salary: 95000,
  hire_date: 1.year.ago,
  manager: manager1
)

employee2 = User.create!(
  email: 'bob.engineer@company.com',
  password: 'password123',
  first_name: 'Bob',
  last_name: 'Engineer',
  role: 'employee',
  department: 'Engineering',
  position: 'Backend Engineer',
  phone: '555-0202',
  address: '321 Code St, City, State 12345',
  salary: 85000,
  hire_date: 6.months.ago,
  manager: manager1
)

employee3 = User.create!(
  email: 'carol.designer@company.com',
  password: 'password123',
  first_name: 'Carol',
  last_name: 'Designer',
  role: 'employee',
  department: 'Product',
  position: 'UX Designer',
  phone: '555-0203',
  address: '654 Design Blvd, City, State 12345',
  salary: 80000,
  hire_date: 8.months.ago,
  manager: manager2
)

# Create feedbacks
Feedback.create!(
  content: 'Great work on the last sprint! Your code quality has improved significantly.',
  author: manager1,
  employee: employee1
)

Feedback.create!(
  content: 'Alice helped me solve a complex bug. Very collaborative!',
  author: employee2,
  employee: employee1
)

Feedback.create!(
  content: 'Bob has been doing excellent work on the API redesign.',
  author: manager1,
  employee: employee2
)

Feedback.create!(
  content: 'Carol\'s designs are always thoughtful and user-focused.',
  author: manager2,
  employee: employee3
)

# Create absence requests
AbsenceRequest.create!(
  user: employee1,
  start_date: 1.week.from_now,
  end_date: 10.days.from_now,
  reason: 'Family vacation',
  status: 'approved'
)

AbsenceRequest.create!(
  user: employee2,
  start_date: 2.weeks.from_now,
  end_date: 2.weeks.from_now + 2.days,
  reason: 'Personal time off',
  status: 'pending'
)

AbsenceRequest.create!(
  user: employee3,
  start_date: 1.month.from_now,
  end_date: 1.month.from_now + 5.days,
  reason: 'Conference attendance',
  status: 'approved'
)

AbsenceRequest.create!(
  user: employee1,
  start_date: 3.weeks.from_now,
  end_date: 3.weeks.from_now + 1.day,
  reason: nil,
  status: 'pending'
)

puts "Seed data created successfully!"
puts "You can login with:"
puts "  Manager: john.manager@company.com / password123"
puts "  Employee: alice.dev@company.com / password123"