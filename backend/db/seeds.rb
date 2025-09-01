# Create C-level executive (top of hierarchy)
cto = User.find_or_create_by(email: 'david.chen@company.com') do |user|
  user.password = 'password123'
  user.first_name = 'David'
  user.last_name = 'Chen'
  user.department = 'Technology'
  user.position = 'Chief Technology Officer'
  user.phone = '555-0001'
  user.address = '1 Executive Plaza, City, State 12345'
  user.salary = 250_000
  user.hire_date = 5.years.ago
end

# Create VPs reporting to CTO
vp_engineering = User.find_or_create_by(email: 'john.smith@company.com') do |user|
  user.password = 'password123'
  user.first_name = 'John'
  user.last_name = 'Smith'
  user.department = 'Engineering'
  user.position = 'VP of Engineering'
  user.phone = '555-0050'
  user.address = '50 VP Lane, City, State 12345'
  user.salary = 180_000
  user.hire_date = 4.years.ago
  user.manager = cto
end

vp_product = User.find_or_create_by(email: 'sarah.johnson@company.com') do |user|
  user.password = 'password123'
  user.first_name = 'Sarah'
  user.last_name = 'Johnson'
  user.department = 'Product'
  user.position = 'VP of Product'
  user.phone = '555-0051'
  user.address = '51 VP Ave, City, State 12345'
  user.salary = 175_000
  user.hire_date = 42.months.ago
  user.manager = cto
end

# Create mid-level managers reporting to VPs
eng_manager = User.find_or_create_by(email: 'michael.williams@company.com') do |user|
  user.password = 'password123'
  user.first_name = 'Michael'
  user.last_name = 'Williams'
  user.department = 'Engineering'
  user.position = 'Engineering Manager'
  user.phone = '555-0101'
  user.address = '123 Manager St, City, State 12345'
  user.salary = 120_000
  user.hire_date = 2.years.ago
  user.manager = vp_engineering
end

product_manager = User.find_or_create_by(email: 'emily.brown@company.com') do |user|
  user.password = 'password123'
  user.first_name = 'Emily'
  user.last_name = 'Brown'
  user.department = 'Product'
  user.position = 'Product Manager'
  user.phone = '555-0102'
  user.address = '456 Lead Ave, City, State 12345'
  user.salary = 110_000
  user.hire_date = 3.years.ago
  user.manager = vp_product
end

# Create employees
employee1 = User.find_or_create_by(email: 'alice.wilson@company.com') do |user|
  user.password = 'password123'
  user.first_name = 'Alice'
  user.last_name = 'Wilson'
  user.department = 'Engineering'
  user.position = 'Senior Developer'
  user.phone = '555-0201'
  user.address = '789 Dev Lane, City, State 12345'
  user.salary = 95_000
  user.hire_date = 1.year.ago
  user.manager = eng_manager
end

employee2 = User.find_or_create_by(email: 'bob.taylor@company.com') do |user|
  user.password = 'password123'
  user.first_name = 'Bob'
  user.last_name = 'Taylor'
  user.department = 'Engineering'
  user.position = 'Backend Engineer'
  user.phone = '555-0202'
  user.address = '321 Code St, City, State 12345'
  user.salary = 85_000
  user.hire_date = 6.months.ago
  user.manager = eng_manager
end

employee3 = User.find_or_create_by(email: 'carol.davis@company.com') do |user|
  user.password = 'password123'
  user.first_name = 'Carol'
  user.last_name = 'Davis'
  user.department = 'Product'
  user.position = 'UX Designer'
  user.phone = '555-0203'
  user.address = '654 Design Blvd, City, State 12345'
  user.salary = 80_000
  user.hire_date = 8.months.ago
  user.manager = product_manager
end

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
Rails.logger.debug '  CTO: david.chen@company.com / password123 (top level)'
Rails.logger.debug '  VP Engineering: john.smith@company.com / password123 (reports to CTO)'
Rails.logger.debug '  VP Product: sarah.johnson@company.com / password123 (reports to CTO)'
Rails.logger.debug '  Eng Manager: michael.williams@company.com / password123 (reports to VP Eng)'
Rails.logger.debug '  Product Manager: emily.brown@company.com / password123 (reports to VP Product)'
Rails.logger.debug '  Employee: alice.wilson@company.com / password123 (reports to Eng Manager)'
Rails.logger.debug '  Employee: bob.taylor@company.com / password123 (reports to Eng Manager)'
Rails.logger.debug '  Employee: carol.davis@company.com / password123 (reports to Product Manager)'
