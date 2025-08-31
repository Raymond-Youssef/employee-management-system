# Create C-level executive (top of hierarchy)
cto = User.create!(
  email: 'david.cto@company.com',
  password: 'password123',
  first_name: 'David',
  last_name: 'Chen',
  department: 'Technology',
  position: 'Chief Technology Officer',
  phone: '555-0001',
  address: '1 Executive Plaza, City, State 12345',
  salary: 250_000,
  hire_date: 5.years.ago
)

# Create VPs reporting to CTO
vp_engineering = User.create!(
  email: 'john.vp@company.com',
  password: 'password123',
  first_name: 'John',
  last_name: 'Smith',
  department: 'Engineering',
  position: 'VP of Engineering',
  phone: '555-0050',
  address: '50 VP Lane, City, State 12345',
  salary: 180_000,
  hire_date: 4.years.ago,
  manager: cto
)

vp_product = User.create!(
  email: 'sarah.vp@company.com',
  password: 'password123',
  first_name: 'Sarah',
  last_name: 'Johnson',
  department: 'Product',
  position: 'VP of Product',
  phone: '555-0051',
  address: '51 VP Ave, City, State 12345',
  salary: 175_000,
  hire_date: 42.months.ago,
  manager: cto
)

# Create mid-level managers reporting to VPs
eng_manager = User.create!(
  email: 'john.manager@company.com',
  password: 'password123',
  first_name: 'John',
  last_name: 'Manager',
  department: 'Engineering',
  position: 'Engineering Manager',
  phone: '555-0101',
  address: '123 Manager St, City, State 12345',
  salary: 120_000,
  hire_date: 2.years.ago,
  manager: vp_engineering
)

product_manager = User.create!(
  email: 'sarah.lead@company.com',
  password: 'password123',
  first_name: 'Sarah',
  last_name: 'Lead',
  department: 'Product',
  position: 'Product Manager',
  phone: '555-0102',
  address: '456 Lead Ave, City, State 12345',
  salary: 110_000,
  hire_date: 3.years.ago,
  manager: vp_product
)

# Create employees
employee1 = User.create!(
  email: 'alice.dev@company.com',
  password: 'password123',
  first_name: 'Alice',
  last_name: 'Developer',
  department: 'Engineering',
  position: 'Senior Developer',
  phone: '555-0201',
  address: '789 Dev Lane, City, State 12345',
  salary: 95_000,
  hire_date: 1.year.ago,
  manager: eng_manager
)

employee2 = User.create!(
  email: 'bob.engineer@company.com',
  password: 'password123',
  first_name: 'Bob',
  last_name: 'Engineer',
  department: 'Engineering',
  position: 'Backend Engineer',
  phone: '555-0202',
  address: '321 Code St, City, State 12345',
  salary: 85_000,
  hire_date: 6.months.ago,
  manager: eng_manager
)

employee3 = User.create!(
  email: 'carol.designer@company.com',
  password: 'password123',
  first_name: 'Carol',
  last_name: 'Designer',
  department: 'Product',
  position: 'UX Designer',
  phone: '555-0203',
  address: '654 Design Blvd, City, State 12345',
  salary: 80_000,
  hire_date: 8.months.ago,
  manager: product_manager
)

# Create feedbacks
Feedback.create!(
  content: 'Great work on the last sprint! Your code quality has improved significantly.',
  author: eng_manager,
  employee: employee1
)

Feedback.create!(
  content: 'Alice helped me solve a complex bug. Very collaborative!',
  author: employee2,
  employee: employee1
)

Feedback.create!(
  content: 'Bob has been doing excellent work on the API redesign.',
  author: eng_manager,
  employee: employee2
)

Feedback.create!(
  content: 'Carol\'s designs are always thoughtful and user-focused.',
  author: product_manager,
  employee: employee3
)

Feedback.create!(
  content: 'John is an excellent engineering manager, great at both technical and people leadership.',
  author: vp_engineering,
  employee: eng_manager
)

Feedback.create!(
  content: 'Sarah shows strong product intuition and cross-functional collaboration.',
  author: vp_product,
  employee: product_manager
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

Rails.logger.debug 'Seed data created successfully!'
Rails.logger.debug 'Multi-level hierarchy created:'
Rails.logger.debug '  CTO: david.cto@company.com / password123 (top level)'
Rails.logger.debug '  VP Engineering: john.vp@company.com / password123 (reports to CTO)'
Rails.logger.debug '  VP Product: sarah.vp@company.com / password123 (reports to CTO)'
Rails.logger.debug '  Eng Manager: john.manager@company.com / password123 (reports to VP Eng)'
Rails.logger.debug '  Product Manager: sarah.lead@company.com / password123 (reports to VP Product)'
Rails.logger.debug '  Employee: alice.dev@company.com / password123 (reports to Eng Manager)'
