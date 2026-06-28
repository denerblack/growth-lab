Event.delete_all
Experiment.delete_all

exp1 = Experiment.create!(
  name: "Onboarding guiado no signup",
  hypothesis: "Se mostrarmos um checklist interativo no primeiro acesso (treatment), a taxa de ativação (activation) aumenta em relação à tela vazia.",
  status: "running",
  primary_metric: "activation"
)

exp2 = Experiment.create!(
  name: "Checkout One-Page Simplificado",
  hypothesis: "Se unificarmos endereço e pagamento na mesma etapa, a métrica de checkout completo (checkout_completed) sobe por reduzir atrito.",
  status: "running",
  primary_metric: "checkout_completed"
)

exp3 = Experiment.create!(
  name: "Paywall com Prova Social B2B",
  hypothesis: "Se exibirmos logos de clientes enterprise no modal de cobrança, a taxa de upgrade (upgrade_pro) aumenta.",
  status: "running",
  primary_metric: "upgrade_pro"
)

exp4 = Experiment.create!(
  name: "Incentivo de Indicação (+1 Mês Grátis)",
  hypothesis: "Se oferecermos 30 dias grátis por amigo convidado, a métrica de convites (invite_sent) dobra.",
  status: "stopped",
  primary_metric: "invite_sent"
)

exp5 = Experiment.create!(
  name: "Novo CTA na Landing Page ('Testar Grátis')",
  hypothesis: "Se mudarmos o texto do botão principal, a intenção de clique (click_intent) sobe.",
  status: "draft",
  primary_metric: "click_intent"
)

# Popula os experimentos com tráfego sintético e métricas dinâmicas
ExperimentTrafficSimulator.new(exp1, control_rate: 0.12, treatment_rate: 0.18).call(visitors: 450)
ExperimentTrafficSimulator.new(exp2, control_rate: 0.25, treatment_rate: 0.32).call(visitors: 800)
ExperimentTrafficSimulator.new(exp3, control_rate: 0.03, treatment_rate: 0.06).call(visitors: 600)
ExperimentTrafficSimulator.new(exp4, control_rate: 0.08, treatment_rate: 0.08).call(visitors: 300)

puts "Seeds prontos: #{Experiment.count} experimentos, #{Event.count} eventos."
puts "Métricas simuladas: activation, checkout_completed, upgrade_pro, invite_sent, click_intent."
