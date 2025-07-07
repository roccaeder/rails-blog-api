FactoryBot.define do
  factory :post do
    title { Faker::Book.title }
    content { Faker::Lorem.paragraph }
    published {
      rand(0..1) == 1 ? true : false
     }
    association :user
  end

  factory :published_post, parent: :post do
    published { true }
  end
end
