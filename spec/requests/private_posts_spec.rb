require "rails_helper"

RSpec.describe "Posts with authentication", type: :request do
  let!(:user) { create(:user) }
  let!(:other_user) { create(:user) }
  let!(:user_post) { create(:post, user: user) }
  let!(:public_post_by_other) { create(:post, user: other_user, published: true) }
  let!(:draft_post_by_other) { create(:post, user: other_user, published: false) }

  let(:auth_headers) { { 'Authorization' => "Bearer #{user.auth_token}" } }
  let(:other_auth_headers) { { 'Authorization' => "Bearer #{other_user.auth_token}" } }

  describe "GET /posts/:id" do
    subject(:get_post) { get "/posts/#{post_id}", headers: request_headers }

    context "when authenticated as a different user" do
      let(:request_headers) { auth_headers }

      context "and requesting a public post" do
        let(:post_id) { public_post_by_other.id }

        it "returns the post" do
          get_post
          expect(response).to have_http_status(:ok)
          json = JSON.parse(response.body).deep_symbolize_keys
          expect(json).to include(:id, :title, :content)
        end
      end

      context "and requesting a draft post" do
        let(:post_id) { draft_post_by_other.id }

        it "returns not found" do
          get_post
          expect(response).to have_http_status(:not_found)
          json = JSON.parse(response.body).deep_symbolize_keys
          expect(json).to include(:error)
        end
      end
    end
  end

  describe "POST /posts" do
    context "when authenticated" do
      let(:post_params) do
        {
          post: {
            title: "New Post",
            content: "This is a new post.",
            published: true
          }
        }
      end

      it "creates a new post" do
        post '/posts', params: post_params, headers: auth_headers
        expect(response).to have_http_status(:created)

        json = JSON.parse(response.body).deep_symbolize_keys
        expect(json).to include(:id, :title, :content, :published)
        expect(json[:title]).to eq("New Post")
      end

      it "returns an error when required fields are missing" do
        post '/posts', params: { post: { title: "" } }, headers: auth_headers
        expect(response).to have_http_status(:unprocessable_entity)

        json = JSON.parse(response.body).deep_symbolize_keys
        expect(json).to include(:error)
      end
    end

    context "when not authenticated" do
      let(:post_params) do
        {
          post: {
            title: "New Post",
            content: "This is a new post.",
            published: true
          }
        }
      end

      it "returns unauthorized" do
        post '/posts', params: post_params
        expect(response).to have_http_status(:unauthorized)

        json = JSON.parse(response.body).deep_symbolize_keys
        expect(json).to include(:error)
      end
    end
  end

  describe "PUT /posts/:id" do
    context "when authenticated" do
      let(:post_params) do
        {
          post: {
            title: "Updated Post",
            content: "This is an updated post.",
            published: false
          }
        }
      end

      it "updates the post" do
        put "/posts/#{user_post.id}", params: post_params, headers: auth_headers
        expect(response).to have_http_status(:ok)

        json = JSON.parse(response.body).deep_symbolize_keys
        expect(json).to include(:id, :title, :content, :published)
        expect(json[:title]).to eq("Updated Post")
      end

      it "returns not found for a non-existent post" do
        put "/posts/999999", params: post_params, headers: auth_headers
        expect(response).to have_http_status(:not_found)

        json = JSON.parse(response.body).deep_symbolize_keys
        expect(json).to include(:error)
      end
    end
  end
end
