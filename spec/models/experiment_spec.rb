require "rails_helper"

# == Schema Information
#
# Table name: experiments
#
#  id             :bigint           not null, primary key
#  hypothesis     :text
#  name           :string           not null
#  primary_metric :string           default("conversion")
#  status         :string           default("draft"), not null
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#
RSpec.describe Experiment, type: :model do
  subject(:experiment) { create(:experiment) }

  describe "#variant_for" do
    it "é determinístico e sticky (mesmo visitante → mesma variante)" do
      v1 = experiment.variant_for("visitor-abc")
      v2 = experiment.variant_for("visitor-abc")
      expect(v1).to eq(v2)
    end

    it "só retorna variantes válidas" do
      100.times do |i|
        expect(Experiment::VARIANTS).to include(experiment.variant_for("v#{i}"))
      end
    end

    it "distribui aproximadamente 50/50 numa amostra grande" do
      counts = Hash.new(0)
      2_000.times { |i| counts[experiment.variant_for("visitor-#{i}")] += 1 }
      # tolerância folgada — só garante que não está degenerado pra um lado
      expect(counts["control"]).to be_within(300).of(1_000)
    end
  end

  describe "#record_exposure!" do
    it "registra uma exposure" do
      expect { experiment.record_exposure!("v1", "control") }
        .to change { experiment.events.where(kind: "exposure").count }.by(1)
    end

    it "é idempotente — não duplica exposure do mesmo visitante" do
      experiment.record_exposure!("v1", "control")
      experiment.record_exposure!("v1", "control")
      expect(experiment.events.where(kind: "exposure", visitor_id: "v1").count).to eq(1)
    end
  end

  describe "#record_conversion!" do
    it "registra conversão para quem já foi exposto" do
      experiment.record_exposure!("v1", "treatment")
      expect { experiment.record_conversion!("v1") }
        .to change { experiment.events.where(kind: "conversion").count }.by(1)
    end

    it "NÃO registra conversão de quem nunca foi exposto (protege o denominador)" do
      expect(experiment.record_conversion!("desconhecido")).to be_nil
      expect(experiment.events.where(kind: "conversion")).to be_empty
    end

    it "herda a variante da exposure original" do
      experiment.record_exposure!("v1", "treatment")
      conversion = experiment.record_conversion!("v1")
      expect(conversion.variant).to eq("treatment")
    end
  end
end
