# Simula a tela que o usuário REAL veria. Demonstra na prática:
#   - atribuição determinística (variant_for)
#   - registro de EXPOSURE (denominador) ao ver a página
#   - registro de CONVERSION (numerador) ao clicar no CTA
class LandingsController < ApplicationController
  before_action :set_experiment

  # GET /experiments/:experiment_id/landing
  def show
    @variant = @experiment.variant_for(visitor_id)
    @experiment.record_exposure!(visitor_id, @variant)
  end

  # POST /experiments/:experiment_id/landing/convert
  def convert
    @experiment.record_conversion!(visitor_id)
    redirect_to experiment_landing_path(@experiment), notice: "Conversão registrada! 🎉"
  end

  private

  def set_experiment
    @experiment = Experiment.find(params[:experiment_id])
  end

  # Identidade estável do visitante via cookie — garante atribuição sticky entre requests.
  def visitor_id
    cookies[:visitor_id] ||= SecureRandom.uuid
  end
end
