# ExperimentStats — avaliação estatística de um A/B test.
#
# Responde às perguntas que uma entrevista de Growth cobra:
#   - Qual a taxa de conversão de cada variante? (numerador = conversions, denominador = exposures)
#   - Qual o lift (efeito relativo)?
#   - O resultado é estatisticamente significativo? (z-test de duas proporções + p-valor)
#   - Qual o intervalo de confiança 95% da diferença? (se cruza 0, é inconclusivo)
#
# Tudo calculado em Ruby puro, sem dependência externa, pra você conseguir
# EXPLICAR cada número numa entrevista.
class ExperimentStats
  Z_95 = 1.959963984540054 # valor crítico z para 95% (bicaudal)

  Arm = Struct.new(:variant, :exposures, :conversions) do
    def rate
      exposures.zero? ? 0.0 : conversions.to_f / exposures
    end
  end

  attr_reader :experiment

  def initialize(experiment)
    @experiment = experiment
    @counts = load_counts
  end

  def control
    arm("control")
  end

  def treatment
    arm("treatment")
  end

  # Lift relativo da treatment sobre o control (ex: 0.12 = +12%).
  def lift
    return 0.0 if control.rate.zero?

    (treatment.rate - control.rate) / control.rate
  end

  # z-test de duas proporções (control vs treatment).
  def z_score
    pc = control.rate
    pt = treatment.rate
    nc = control.exposures
    nt = treatment.exposures
    return 0.0 if nc.zero? || nt.zero?

    pooled = (control.conversions + treatment.conversions).to_f / (nc + nt)
    se = Math.sqrt(pooled * (1 - pooled) * (1.0 / nc + 1.0 / nt))
    return 0.0 if se.zero?

    (pt - pc) / se
  end

  # p-valor bicaudal a partir do z-score (via CDF da normal padrão).
  def p_value
    2 * (1 - normal_cdf(z_score.abs))
  end

  def significant?
    total_exposures.positive? && p_value < 0.05
  end

  # Intervalo de confiança 95% da DIFERENÇA de proporções (treatment - control).
  # Se o intervalo cruza zero, não há evidência de diferença real.
  def confidence_interval
    pc = control.rate
    pt = treatment.rate
    nc = control.exposures
    nt = treatment.exposures
    return [0.0, 0.0] if nc.zero? || nt.zero?

    se = Math.sqrt((pc * (1 - pc) / nc) + (pt * (1 - pt) / nt))
    diff = pt - pc
    [diff - Z_95 * se, diff + Z_95 * se]
  end

  def total_exposures
    control.exposures + treatment.exposures
  end

  # Resumo legível pronto pra serializar (usado pela ilha Vue e pelos specs).
  def as_json(*)
    lo, hi = confidence_interval
    {
      control:   serialize_arm(control),
      treatment: serialize_arm(treatment),
      lift: lift.round(4),
      z_score: z_score.round(4),
      p_value: p_value.round(4),
      significant: significant?,
      confidence_interval: [lo.round(4), hi.round(4)],
      total_exposures: total_exposures
    }
  end

  private

  def arm(variant)
    metric = experiment.primary_metric.presence || "conversion"
    conv_count = @counts.dig(variant, metric) || @counts.dig(variant, "conversion") || 0
    Arm.new(variant, @counts.dig(variant, "exposure") || 0, conv_count)
  end

  def serialize_arm(arm)
    { exposures: arm.exposures, conversions: arm.conversions, rate: arm.rate.round(4) }
  end

  # Uma única query agregada: { "control" => { "exposure" => 50, ... }, ... }
  # Evita N+1 e carregar milhares de eventos na memória.
  def load_counts
    experiment.events
              .group(:variant, :kind)
              .count
              .each_with_object(Hash.new { |h, k| h[k] = {} }) do |((variant, kind), n), acc|
                acc[variant][kind] = n
              end
  end

  # CDF da distribuição normal padrão via função erro (aproximação de Abramowitz & Stegun).
  def normal_cdf(x)
    0.5 * (1 + erf(x / Math.sqrt(2)))
  end

  def erf(x)
    t = 1.0 / (1.0 + 0.3275911 * x.abs)
    y = 1.0 - (((((1.061405429 * t - 1.453152027) * t) + 1.421413741) * t - 0.284496736) * t + 0.254829592) * t * Math.exp(-x * x)
    x.negative? ? -y : y
  end
end
