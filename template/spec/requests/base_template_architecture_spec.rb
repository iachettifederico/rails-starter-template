require "rails_helper"

RSpec.describe "Base template setup", type: :request do
  it "eager-loads domain architecture directories" do
    expect(Rails.application.config.eager_load_paths).to include(
      Rails.root.join("app/domain"),
      Rails.root.join("app/adapters"),
      Rails.root.join("app/systems")
    )
  end
end
