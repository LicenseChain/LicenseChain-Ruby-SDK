# frozen_string_literal: true

require "test_helper"

RSpec.describe LicenseChain::Services::LicenseService do
  let(:calls) { [] }
  let(:client) do
    calls_ref = calls
    fake = Object.new
    fake.define_singleton_method(:post) do |path, body|
      calls_ref << { path: path, body: body }
      { ok: true }
    end
    fake
  end
  let(:service) { described_class.new(client) }

  it "posts the documented activate and deactivate bodies" do
    service.activate("KEY-1", " device-1 ", " Laptop ")
    service.activate("KEY-1")
    service.deactivate("KEY-1", "lca_token", "device-1")
    service.deactivate("KEY-1", "lca_token")

    expect(calls[0]).to eq(path: "/licenses/activate", body: { key: "KEY-1", hwuid: "device-1", label: "Laptop" })
    expect(calls[1][:path]).to eq("/licenses/activate")
    expect(calls[1][:body][:hwuid]).to match(/\A[0-9a-f]{64}\z/)
    expect(calls[2]).to eq(path: "/licenses/deactivate", body: { key: "KEY-1", activationToken: "lca_token", hwuid: "device-1" })
    expect(calls[3]).to eq(path: "/licenses/deactivate", body: { key: "KEY-1", activationToken: "lca_token" })
    expect { service.deactivate("KEY-1", " ") }.to raise_error(LicenseChain::ValidationError)
  end
end
