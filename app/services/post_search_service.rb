class PostSearchService
  def self.search(posts, search_term)
    posts.where("LOWER(title) LIKE :search", search: "%#{search_term}%")
  end
end
