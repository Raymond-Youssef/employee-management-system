Fabricator(:user) do
  email { Faker::Internet.unique.email }
  password { 'password123' }
  first_name { Faker::Name.first_name }
  last_name { Faker::Name.last_name }
  department { Faker::Commerce.department }
  position { Faker::Job.title }
  phone { Faker::PhoneNumber.phone_number }
  address { Faker::Address.full_address }
  salary { Faker::Number.between(from: 50_000, to: 150_000) }
  hire_date { Faker::Date.backward(days: 365) }
end

Fabricator(:user_with_manager, from: :user) do
  manager { Fabricate(:user) }
end
