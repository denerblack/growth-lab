require "rails_helper"

RSpec.describe "Landings", type: :request do
  let(:experiment) { create(:experiment) }

  describe "GET /experiments/:id/landing" do
    it "renderiza a landing e registra uma exposure" do
      expect {
        get experiment_landing_path(experiment)
      }.to change { experiment.events.where(kind: "exposure").count }.by(1)

      expect(response).to have_http_status(:ok)
    end

    it "mantém a mesma variante entre requests (sticky via cookie)" do
      get experiment_landing_path(experiment)
      first_variant = experiment.events.where(kind: "exposure").last.variant

      # segunda visita reusa o cookie visitor_id → mesma variante, sem nova exposure
      get experiment_landing_path(experiment)
      expect(experiment.events.where(kind: "exposure").count).to eq(1)
      expect(experiment.events.where(kind: "exposure").last.variant).to eq(first_variant)
    end
  end

  describe "POST /experiments/:id/landing/convert" do
    it "registra conversão para um visitante já exposto" do
      get experiment_landing_path(experiment) # cria exposure + cookie

      expect {
        post convert_experiment_landing_path(experiment)
      }.to change { experiment.events.where(kind: "conversion").count }.by(1)

      expect(response).to redirect_to(experiment_landing_path(experiment))
    end

    it "não cria conversão sem exposure prévia (sem cookie de visitante)" do
      expect {
        post convert_experiment_landing_path(experiment)
      }.not_to change { experiment.events.where(kind: "conversion").count }
    end
  end
end
