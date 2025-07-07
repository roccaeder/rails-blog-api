require 'rails_helper'

RSpec.describe 'Posts', type: :request do
  describe 'GET /posts' do
    it 'should returns OK' do
      get '/posts'
      payload = JSON.parse(response.body)
      expect(payload).to be_empty
      expect(response).to have_http_status(200)
    end

    describe 'search' do
      let!(:post1) { create(:published_post, title: 'Hello World') }
      let!(:post2) { create(:published_post, title: 'hello Rails') }
      let!(:post3) { create(:published_post, title: 'Different') }

      it 'returns posts with title containing search term' do
        get '/posts?search=hello'
        payload = JSON.parse(response.body)

        expect(payload).to_not be_empty
        expect(payload.size).to eq(2)
        expect(payload.map { |p| p['title'] }).to match_array([ post1.title, post2.title ])
        expect(response).to have_http_status(200)
      end
    end
  end

  describe 'with data in DB' do
    let!(:posts) { create_list(:post, 5, published: true) }
    before { get '/posts' }

    it 'returns all the published posts' do
      payload = JSON.parse(response.body)
      expect(payload.size).to eq(posts.size)
      expect(response).to have_http_status(200)
    end
  end

  describe 'GET /posts/{id}' do
    let!(:post) { create(:published_post) }
    let(:auth_headers) { { 'Authorization' => "Bearer #{post.user.auth_token}" } }

    it 'returns the post' do
      get "/posts/#{post.id}", headers: auth_headers
      payload = JSON.parse(response.body)
      expect(payload['id']).to eq(post.id)
      expect(payload['title']).to eq(post.title)
      expect(payload['content']).to eq(post.content)
      expect(payload['author']['name']).to eq(post.user.name)
      expect(payload['author']['email']).to eq(post.user.email)
      expect(payload['author']['id']).to eq(post.user.id)
      expect(response).to have_http_status(200)
    end
  end

  describe "POST /posts" do
    let!(:user) { create(:user) }
    let(:auth_headers) { { 'Authorization' => "Bearer #{user.auth_token}" } }
    it "creates a new post" do
      post_params = {
        post: {
          title: "New Post",
          content: "This is a new post.",
          published: true,
          user_id: user.id
        }
      }

      post '/posts', params: post_params, headers: auth_headers
      expect(response).to have_http_status(:created)

      payload = JSON.parse(response.body)
      expect(payload['title']).to eq("New Post")
      expect(payload['content']).to eq("This is a new post.")
      expect(payload['published']).to be true
      expect(payload['author']['id']).to eq(user.id)
    end

    it "return error message on invalid post" do
      post_params = {
        post: {
          content: "This is a new post.",
          published: true,
          user_id: user.id
        }
      }

      post '/posts', params: post_params, headers: auth_headers
      expect(response).to have_http_status(:unprocessable_entity)

      payload = JSON.parse(response.body)
      expect(payload).to_not be_empty
      expect(payload['error']).to_not be_empty
    end
  end

  describe "PUT /posts/{id}" do
    let!(:article) { create(:post) }
    let(:auth_headers) { { 'Authorization' => "Bearer #{article.user.auth_token}" } }
    it "update a post" do
      post_params = {
        post: {
          title: "New Post",
          content: "This is a new post.",
          published: true
        }
      }

      put "/posts/#{article.id}", params: post_params, headers: auth_headers
      expect(response).to have_http_status(:ok)

      payload = JSON.parse(response.body)
      expect(payload['id']).to eq(article.id)
      expect(payload['title']).to eq("New Post")
      expect(payload['content']).to eq("This is a new post.")
      expect(payload['published']).to be true
    end

    it "return error message on invalid post" do
      post_params = {
        post: {
          title: nil,
          content: nil,
          published: false
        }
      }

      put "/posts/#{article.id}", params: post_params, headers: auth_headers
      expect(response).to have_http_status(:unprocessable_entity)

      payload = JSON.parse(response.body)
      expect(payload).to_not be_empty
      expect(payload['error']).to_not be_empty
    end
  end
end
