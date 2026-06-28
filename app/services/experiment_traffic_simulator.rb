# Gera tráfego sintético pra você ver as estatísticas se moverem sem precisar
# clicar 200 vezes. NÃO faz parte de um app real — é só ferramenta de estudo/demo.
#
# Modela a treatment como ligeiramente melhor (12% vs 10% de conversão), pra você
# observar o p-valor caindo conforme a amostra cresce.
class ExperimentTrafficSimulator
  BASE_RATES = { "control" => 0.10, "treatment" => 0.12 }.freeze

  def initialize(experiment, control_rate: 0.10, treatment_rate: 0.12)
    @experiment = experiment
    @rates = { "control" => control_rate, "treatment" => treatment_rate }
  end

  def call(visitors: 200)
    visitors.times do
      vid = SecureRandom.uuid
      variant = @experiment.variant_for(vid)
      @experiment.record_exposure!(vid, variant)
      @experiment.record_conversion!(vid) if rand < @rates.fetch(variant, 0.1)
    end
  end
end
