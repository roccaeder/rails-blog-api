require 'rails_helper'

RSpec.describe 'Health endpoint', type: :request do
  before { get '/health' }

  it 'returns OK' do
    payload = JSON.parse(response.body)
    expect(payload).not_to be_empty
    expect(payload['API']).to eq('OK')
  end

  it 'returns status code 200' do
    expect(response).to have_http_status(200)
  end
end
