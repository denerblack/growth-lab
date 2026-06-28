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
class Experiment < ApplicationRecord
  VARIANTS = %w[control treatment].freeze
  STATUSES = %w[draft running stopped].freeze

  has_many :events, dependent: :destroy

  validates :name, presence: true
  validates :status, inclusion: { in: STATUSES }

  scope :running, -> { where(status: "running") }

  # --- Atribuição determinística e sticky -------------------------------------
  # O MESMO visitante sempre cai na MESMA variante (sticky), sem precisar gravar
  # nada no banco a cada request. Usamos um hash estável de (experiment + visitor)
  # e dividimos 50/50. Isso é reproduzível e evita "flicker" de variante.
  def variant_for(visitor_id)
    digest = Digest::SHA256.hexdigest("#{id}:#{visitor_id}")
    bucket = digest[0, 8].to_i(16) % 100   # 0..99
    bucket < 50 ? "control" : "treatment"
  end

  # Registra a EXPOSURE (denominador): o visitante de fato viu a variante.
  # Idempotente — o índice único impede exposures duplicadas do mesmo visitante.
  def record_exposure!(visitor_id, variant)
    events.find_or_create_by!(visitor_id: visitor_id, kind: "exposure") do |e|
      e.variant = variant
    end
  rescue ActiveRecord::RecordNotUnique
    retry
  end

  # Registra a CONVERSION (numerador): só conta se o visitante já foi exposto.
  def record_conversion!(visitor_id, metric_kind = primary_metric.presence || "conversion")
    exposure = events.find_by(visitor_id: visitor_id, kind: "exposure")
    return nil unless exposure # nunca converte quem não viu o teste

    events.create!(visitor_id: visitor_id, variant: exposure.variant, kind: metric_kind)
  end

  def running?
    status == "running"
  end
end
