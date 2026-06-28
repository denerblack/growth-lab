import os

pt_content = r"""# Guia Definitivo de Growth Hacking & Experimentos (Rails 8)

Este guia prático e estatístico foi estruturado para servir de referência completa na arquitetura de experimentos e na preparação para vagas de nível Senior Product Engineer (Growth Team).

---

## 1. Glossário Estatístico e Fórmulas Exatas

Para validar experimentos A/B com rigor matemático determinístico, utilizamos as seguintes métricas e cálculos:

* **Exposures (N)**: Total de visitantes únicos expostos a uma determinada variante.
* **Conversions (C)**: Total de visitantes únicos que realizaram a ação de conversão desejada.
* **Conversion Rate (CR - Taxa de Conversão)**: A proporção de sucesso da amostra.
  $$\text{CR} = \frac{C}{N}$$
* **Lift (Ganho Relativo)**: O ganho percentual relativo da Variante (B) em relação ao Controle (A).
  $$\text{Lift} = \left( \frac{\text{CR}_B - \text{CR}_A}{\text{CR}_A} \right) \times 100$$
* **Standard Error (SE - Erro Padrão)**: Mede a precisão e a incerteza da taxa de conversão na amostra.
  $$\text{SE} = \sqrt{\frac{\text{CR} \times (1 - \text{CR})}{N}}$$
* **Z-Score ($z$)**: O número de desvios padrão que separa o desempenho dos grupos experimental e controle.
  $$z = \frac{\text{CR}_B - \text{CR}_A}{\sqrt{\text{SE}_A^2 + \text{SE}_B^2}}$$
* **Teste Z (Z-Test)**: Teste de hipótese estatística que assume distribuição normal para comparar as taxas de conversão de duas amostras independentes e comprovar se a diferença observada é real ou fruto do acaso.
* **P-Value ($p$ - Valor-p)**: A probabilidade de obter o resultado observado assumindo que a Hipótese Nula (nenhuma diferença real) seja verdadeira.
  * **Regra de Ouro**: $p < 0.05$ (significância estatística $\ge 95\%$).
* **Intervalo de Confiança 95% (IC 95%)**: A faixa estimada de valores onde o ganho real do experimento provavelmente se encontra.
  $$\text{IC} = (\text{CR}_B - \text{CR}_A) \pm 1.96 \times \sqrt{\text{SE}_A^2 + \text{SE}_B^2}$$
  * **Regra do Zero**: Se o intervalo cruza o valor $0$ (exemplo: $-1.2\%$ a $+3.4\%$), o resultado é **inconclusivo / empate técnico**, pois matematicamente existe a chance de o impacto real ser nulo ou negativo.
* **SRM (Sample Ratio Mismatch)**: Verificação estatística (via Qui-Quadrado) para confirmar se o tráfego foi distribuído na proporção correta (ex: 50/50). Um desvio indica bugs de rastreamento ou viés na alocação.
* **Sample Size (Tamanho da Amostra)**: Cálculo prévio de tráfego necessário para atingir poder estatístico adequado (geralmente $80\%$) antes de iniciar o teste.
* **Guardrail Metrics (Métricas de Proteção)**: Métricas críticas de negócio (ex: tempo de carregamento, taxa de cancelamento, crashes) monitoradas para garantir que a variante vencedora não degrade o ecossistema geral.

---

## 2. Arquitetura do Projeto Growth Lab (Rails 8)

O projeto `growth_lab` implementa uma engine moderna de experimentação full-stack:

* **Atribuição Determinística (Sticky)**: Sorteio de visitantes feito via hash `SHA256` do ID do usuário ou sessão, garantindo consistência sem sobrecarregar consultas ao banco de dados.
* **Hotwire (Turbo + Stimulus)**: Atualização de elementos dinâmicos na interface. A mensagem de log `Content missing` ocorre como comportamento padrão do Turbo ao tentar buscar fragmentos em um banco de dados recém-criado e ainda vazio.
* **Isla Vue.js**: Montagem de componentes reativos isolados via `importmap` nativo do Rails, eliminando a complexidade de bundlers externos (Zero React).

### Comandos Essenciais de Operação

1. **Criar e Popular o Banco de Dados (Setup Inicial)**:
   ```bash
   bin/rails db:prepare db:seed
   ```
   *(Gera as tabelas no PostgreSQL via Docker e cria dados de visitantes de teste).*

2. **Subir o Servidor de Desenvolvimento**:
   ```bash
   bin/dev
   # ou alternativa tradicional:
   bin/rails s -p 3000
   ```
   Acesse o dashboard interativo em `http://localhost:3000`.
"""

en_content = r"""# Definitive Guide to Growth Hacking & Experiments (Rails 8)

This practical and statistical guide is structured as a complete reference for experimentation architecture and interview preparation for Senior Product Engineer (Growth Team) roles.

---

## 1. Statistical Glossary & Exact Formulas

To validate A/B experiments with deterministic mathematical rigor, we use the following core metrics and calculations:

* **Exposures (N)**: Total unique visitors exposed to a specific variant.
* **Conversions (C)**: Total unique visitors who successfully performed the desired target action.
* **Conversion Rate (CR)**: The success ratio of the sample group.
  $$\text{CR} = \frac{C}{N}$$
* **Lift (Relative Gain)**: The relative percentage improvement of Variant (B) over Control (A).
  $$\text{Lift} = \left( \frac{\text{CR}_B - \text{CR}_A}{\text{CR}_A} \right) \times 100$$
* **Standard Error (SE)**: Measures the precision and sampling uncertainty of the conversion rate.
  $$\text{SE} = \sqrt{\frac{\text{CR} \times (1 - \text{CR})}{N}}$$
* **Z-Score ($z$)**: The number of standard deviations separating the performance of the control and experimental groups.
  $$z = \frac{\text{CR}_B - \text{CR}_A}{\sqrt{\text{SE}_A^2 + \text{SE}_B^2}}$$
* **Z-Test**: A statistical hypothesis test assuming a normal distribution used to compare the conversion rates of two independent samples and verify whether the observed difference is real or random noise.
* **P-Value ($p$)**: The probability of obtaining the observed results assuming the Null Hypothesis (no real difference) is true.
  * **Golden Rule**: $p < 0.05$ indicates statistical significance ($\ge 95\%$).
* **95% Confidence Interval (95% CI)**: The estimated range of values where the true experimental gain likely falls.
  $$\text{CI} = (\text{CR}_B - \text{CR}_A) \pm 1.96 \times \sqrt{\text{SE}_A^2 + \text{SE}_B^2}$$
  * **Zero-Crossing Rule**: If the confidence interval crosses $0$ (e.g., $-1.2\%$ to $+3.4\%$), the test is **inconclusive / statistical tie**, as there is a mathematical probability that the true impact is zero or negative.
* **SRM (Sample Ratio Mismatch)**: A statistical check (via Chi-Square) to verify if traffic was split in the expected proportions (e.g., 50/50). Mismatches indicate tracking bugs or assignment bias.
* **Sample Size**: Pre-calculating the required traffic volume to achieve adequate statistical power (typically $80\%$) before launching an experiment.
* **Guardrail Metrics**: Critical business metrics (e.g., page load latency, unsubscribe rate, error rates) monitored to ensure a winning growth variant does not negatively impact core system health.

---

## 2. Growth Lab Project Architecture (Rails 8)

The `growth_lab` application implements a modern full-stack experimentation engine:

* **Deterministic Assignment (Sticky)**: Visitor assignment calculated via `SHA256` hashing of user/session IDs, guaranteeing consistent variant delivery without heavy database lookups.
* **Hotwire (Turbo + Stimulus)**: Real-time UI updates. The `Content missing` log notice is standard Turbo behavior when requesting dynamic frames on a freshly initialized, empty database.
* **Vue.js Island**: Reactive UI components mounted via native Rails `importmap`, eliminating Node bundler overhead (Zero React).

### Essential Operational Commands

1. **Database Setup & Seed**:
   ```bash
   bin/rails db:prepare db:seed
   ```
   *(Initializes PostgreSQL tables via Docker and populates initial sample visitors).*

2. **Start Development Server**:
   ```bash
   bin/dev
   # or traditional server:
   bin/rails s -p 3000
   ```
   Access the interactive analytics dashboard at `http://localhost:3000`.
"""

paths_pt = [
    "/home/dener/.picoclaw/workspace/skills/zuri/guia_growth_experiments.md",
    "/home/dener/studies/live-coding-ror/growth_lab/guia_growth_experiments.md"
]

paths_en = [
    "/home/dener/.picoclaw/workspace/skills/zuri/guide_growth_experiments.md",
    "/home/dener/studies/live-coding-ror/growth_lab/guide_growth_experiments.md"
]

for p in paths_pt:
    os.makedirs(os.path.dirname(p), exist_ok=True)
    with open(p, "w", encoding="utf-8") as f:
        f.write(pt_content.strip() + "\n")
    print(f"✅ PT Definitivo salvo: {p}")

for p in paths_en:
    os.makedirs(os.path.dirname(p), exist_ok=True)
    with open(p, "w", encoding="utf-8") as f:
        f.write(en_content.strip() + "\n")
    print(f"✅ EN Definitivo salvo: {p}")