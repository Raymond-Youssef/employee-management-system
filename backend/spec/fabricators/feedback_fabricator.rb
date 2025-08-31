Fabricator(:feedback) do
  content { Faker::Lorem.paragraph(sentence_count: 3) }
  author { Fabricate(:user) }
  employee { Fabricate(:user) }
end
