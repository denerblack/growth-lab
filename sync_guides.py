import os

content_pt = """# 📈 Guia Definitivo de Growth Hacking & Experimentos (A/B Testing)

Este guia prático e estatístico foi desenhado para o projeto **Growth Lab** (Rails 8) e para gabaritar entrevistas de nível Sênior (ex: Hubstaff).

---

## 1. Conceitos Fundamentais

Um motor de Teste A/B divide o tráfego de visitantes de forma determinística (ex: via hash `SHA256` sticky) entre o grupo **Controle (A)** e a **Variante (B)** para medir o impacto real de uma nova funcionalidade.

### Métricas-Base
* **Exposures (N)**: Total de visitantes únicos expostos à variante *(denominador)*.
* **Conversions (C)**: Total de visitantes que realizaram a ação desejada *(numerador)*.
* **Conversion Rate (CR)**: Taxa de conversão bruta do grupo.
  `CR = C / N`

---

## 2. Validação Estatística & Fórmulas

Para garantir que o resultado não foi mero acaso (Sorte vs. Determinismo), utilizamos estatística frequentista:

### Lift (Ganho Relativo)
Mede o quanto a Variante (B) melhorou em relação ao Controle (A):
`Lift = ((CR_B - CR_A) / CR_A) * 100`

### Standard Error (SE - Erro Padrão)
Mede a precisão e a incerteza da amostra:
`SE = √[ (CR * (1 - CR)) / N ]`

### Z-Score (Teste z)
O **Teste z** calcula quantos desvios padrão separam o desempenho dos dois grupos na curva normal:
`z = (CR_B - CR_A) / √[ SE_A² + SE_B² ]`

### P-Value (p)
A probabilidade do resultado obtido ser puro acaso (Hipótese Nula).
* **Regra de Ouro**: `p < 0.05` (Significância Estatística > 95%). Se `p >= 0.05`, o teste é inconclusivo.

### Intervalo de Confiança (IC 95%)
A faixa de valores onde o ganho real do experimento provavelmente está:
`IC = (CR_B - CR_A) ± 1.96 * √[ SE_A² + SE_B² ]`
> ⚠️ **Regra do Zero**: Se o intervalo cruzar o zero (ex: -1.2% a +3.4%), o teste é **Inconclusivo** (empate técnico).

---

## 3. Guia Rápido de Execução (Rails 8 / Growth Lab)

1. **Preparar e Popular o Banco (Seed)**:
   ```bash
   bin/rails db:prepare db:seed
   ```
   *(Gera experimentos e 440 eventos simulados no PostgreSQL).*

2. **Subir o Servidor**:
   ```bash
   bin/dev
   ```
   *(Ou `bin/rails s`)*.

3. **Acessar no Navegador**:
   Abra `http://localhost:3000` e acompanhe os gráficos de Teste A/B atualizando em tempo real!
"""

content_en = """# 📈 Definitive Guide to Growth Hacking & Experiments (A/B Testing)

This practical and statistical guide is designed for the **Growth Lab** project (Rails 8) and to ace Senior-level interviews (e.g., Hubstaff).

---

## 1. Core Concepts

An A/B Testing engine deterministically splits visitor traffic (e.g., via sticky `SHA256` hashing) between **Control (A)** and **Variant (B)** to measure the true impact of a feature.

### Base Metrics
* **Exposures (N)**: Total unique visitors exposed to the variant *(denominator)*.
* **Conversions (C)**: Total visitors who performed the target action *(numerator)*.
* **Conversion Rate (CR)**: Raw success rate of the group.
  `CR = C / N`

---

## 2. Statistical Validation & Formulas

To prove the results weren't just random luck (Luck vs. Determinism), we use frequentist statistics:

### Lift (Relative Gain)
Measures how much Variant (B) improved over Control (A):
`Lift = ((CR_B - CR_A) / CR_A) * 100`

### Standard Error (SE)
Measures sample precision and uncertainty:
`SE = √[ (CR * (1 - CR)) / N ]`

### Z-Score (z-test)
The **z-test** calculates how many standard deviations separate the two groups on a normal distribution curve:
`z = (CR_B - CR_A) / √[ SE_A² + SE_B² ]`

### P-Value (p)
The probability that the observed result happened by chance (Null Hypothesis).
* **Golden Rule**: `p < 0.05` (Statistical Significance > 95%). If `p >= 0.05`, the test is inconclusive.

### Confidence Interval (CI 95%)
The range of values where the true experiment lift likely falls:
`CI = (CR_B - CR_A) ± 1.96 * √[ SE_A² + SE_B² ]`
> ⚠️ **Zero Rule**: If the interval crosses zero (e.g., -1.2% to +3.4%), the test is **Inconclusive** (statistical tie).

---

## 3. Quickstart Guide (Rails 8 / Growth Lab)

1. **Prepare and Seed Database**:
   ```bash
   bin/rails db:prepare db:seed
   ```
   *(Generates simulated experiments and 440 events in PostgreSQL).*

2. **Start Development Server**:
   ```bash
   bin/dev
   ```
   *(Or `bin/rails s`)*.

3. **Open in Browser**:
   Navigate to `http://localhost:3000` and watch real-time A/B Testing charts update!
"""

paths_pt = [
    '/home/dener/.picoclaw/workspace/skills/zuri/guia_growth_experiments.md',
    '/home/dener/studies/live-coding-ror/growth_lab/guia_growth_experiments.md'
]

paths_en = [
    '/home/dener/.picoclaw/workspace/skills/zuri/guide_growth_experiments.md',
    '/home/dener/studies/live-coding-ror/growth_lab/guide_growth_experiments.md'
]

for p in paths_pt:
    os.makedirs(os.path.dirname(p), exist_ok=True)
    with open(p, 'w', encoding='utf-8') as f:
        f.write(content_pt)
    print(f"Synced PT: {p}")

for p in paths_en:
    os.makedirs(os.path.dirname(p), exist_ok=True)
    with open(p, 'w', encoding='utf-8') as f:
        f.write(content_en)
    print(f"Synced EN: {p}")