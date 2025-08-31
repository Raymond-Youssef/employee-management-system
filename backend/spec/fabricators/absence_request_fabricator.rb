Fabricator(:absence_request) do
  user { Fabricate(:user) }
  start_date { Time.zone.today }
  end_date { Date.tomorrow }
  reason { Faker::Lorem.sentence }
  status { 'pending' }
end

Fabricator(:approved_absence_request, from: :absence_request) do
  status { 'approved' }
end

Fabricator(:rejected_absence_request, from: :absence_request) do
  status { 'rejected' }
end
