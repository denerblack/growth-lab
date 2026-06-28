# == Schema Information
#
# Table name: events
#
#  id            :bigint           not null, primary key
#  kind          :string           not null
#  variant       :string           not null
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#  experiment_id :bigint           not null
#  visitor_id    :string           not null
#
# Indexes
#
#  index_events_on_experiment_id                       (experiment_id)
#  index_events_on_experiment_id_and_variant_and_kind  (experiment_id,variant,kind)
#  index_events_unique_visitor_kind                    (experiment_id,visitor_id,kind) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (experiment_id => experiments.id)
#
class Event < ApplicationRecord
  KINDS = %w[exposure conversion].freeze

  belongs_to :experiment

  validates :visitor_id, presence: true
  validates :variant, inclusion: { in: Experiment::VARIANTS }
  validates :kind, presence: true

  # Tempo real: ao registrar um evento, empurra o painel de stats atualizado
  # para todos os clientes que estão assistindo o experimento (Turbo Stream via WebSocket).
  after_create_commit :broadcast_stats

  private

  def broadcast_stats
    broadcast_replace_to(
      experiment,
      target: "experiment_stats",
      partial: "experiments/stats",
      locals: { experiment: experiment, stats: ExperimentStats.new(experiment) }
    )
  end
end
