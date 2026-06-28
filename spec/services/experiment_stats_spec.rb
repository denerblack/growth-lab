require "rails_helper"

RSpec.describe ExperimentStats do
  let(:experiment) { create(:experiment) }

  # Cria `exposures` exposições e `conversions` conversões para uma variante,
  # com visitor_ids únicos (respeitando o índice único de exposure).
  def seed_arm(variant, exposures:, conversions:)
    exposures.times do |i|
      vid = "#{variant}-#{i}"
      experiment.events.create!(visitor_id: vid, variant: variant, kind: "exposure")
      experiment.events.create!(visitor_id: vid, variant: variant, kind: "conversion") if i < conversions
    end
  end

  describe "taxas e lift" do
    before do
      seed_arm("control",   exposures: 100, conversions: 10) # 10%
      seed_arm("treatment", exposures: 100, conversions: 20) # 20%
    end

    it "calcula a taxa de conversão de cada braço" do
      stats = described_class.new(experiment)
      expect(stats.control.rate).to be_within(0.001).of(0.10)
      expect(stats.treatment.rate).to be_within(0.001).of(0.20)
    end

    it "calcula o lift relativo (treatment vs control)" do
      stats = described_class.new(experiment)
      expect(stats.lift).to be_within(0.001).of(1.0) # +100%
    end
  end

  describe "significância (z-test de duas proporções)" do
    it "detecta significância num caso de livro (100/1000 vs 150/1000)" do
      seed_arm("control",   exposures: 1_000, conversions: 100) # 10%
      seed_arm("treatment", exposures: 1_000, conversions: 150) # 15%
      stats = described_class.new(experiment)

      expect(stats.z_score).to be_within(0.05).of(3.38)
      expect(stats.p_value).to be < 0.05
      expect(stats.significant?).to be(true)
    end

    it "é inconclusivo com amostra pequena, mesmo com lift aparente" do
      seed_arm("control",   exposures: 20, conversions: 2) # 10%
      seed_arm("treatment", exposures: 20, conversions: 4) # 20%
      stats = described_class.new(experiment)

      expect(stats.significant?).to be(false)
      lo, hi = stats.confidence_interval
      expect(lo).to be < 0       # IC cruza zero → não dá pra concluir
      expect(hi).to be > 0
    end

    it "não quebra sem nenhum dado" do
      stats = described_class.new(experiment)
      expect(stats.total_exposures).to eq(0)
      expect(stats.significant?).to be(false)
      expect(stats.p_value).to be_a(Float)
    end
  end

  describe "#as_json" do
    before do
      seed_arm("control",   exposures: 50, conversions: 5)
      seed_arm("treatment", exposures: 50, conversions: 10)
    end

    it "expõe o payload consumido pela ilha Vue" do
      json = described_class.new(experiment).as_json
      expect(json).to include(:control, :treatment, :lift, :p_value, :significant, :confidence_interval, :total_exposures)
      expect(json[:control]).to include(:exposures, :conversions, :rate)
      expect(json[:total_exposures]).to eq(100)
    end
  end
end
