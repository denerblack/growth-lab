import os

pt_files = [
    "/home/dener/.picoclaw/workspace/skills/zuri/guia_growth_experiments.md",
    "/home/dener/studies/live-coding-ror/growth_lab/guia_growth_experiments.md"
]

en_files = [
    "/home/dener/.picoclaw/workspace/skills/zuri/guide_growth_experiments.md",
    "/home/dener/studies/live-coding-ror/growth_lab/guide_growth_experiments.md"
]

pt_definitions = """
---
## Glossário Detalhado de Fórmulas e Termos de Growth

* **Exposures (N)**: Total de visitantes expostos à variante (contagem bruta).
* **Conversions (C)**: Total de visitantes que realizaram a conversão.
* **Conversion Rate (CR)**: Taxa de sucesso do grupo (`CR = C / N`).
* **Lift**: Ganho percentual relativo da Variante (B) sobre o Controle (A):
  `Lift = ((CR_B - CR_A) / CR_A) * 100`
* **Standard Error (SE)**: Erro padrão da proporção (precisão da amostra):
  `SE = √[ (CR * (1 - CR)) / N ]`
* **Z-Score (z)**: Desvios padrão separando os dois grupos:
  `z = (CR_B - CR_A) / √[ SE_A² + SE_B² ]`
* **Teste Z**: Teste estatístico na curva normal para validar a diferença entre variantes.
* **P-Value (p)**: Probabilidade de ser acaso (Regra: `p < 0.05` comprovam significância).
* **Intervalo de Confiança (IC 95%)**: Faixa estimada do ganho real:
  `IC = (CR_B - CR_A) ± 1.96 * √[ SE_A² + SE_B² ]`
  *(Nota: Se o intervalo cruzar o zero, o resultado é inconclusivo / empate técnico).*
"""

en_definitions = """
---
## Detailed Glossary of Growth Formulas and Terms

* **Exposures (N)**: Total visitors exposed to the variant (raw count).
* **Conversions (C)**: Total visitors who completed the conversion.
* **Conversion Rate (CR)**: Success rate of the group (`CR = C / N`).
* **Lift**: Relative percentage gain of Variant (B) over Control (A):
  `Lift = ((CR_B - CR_A) / CR_A) * 100`
* **Standard Error (SE)**: Standard error of proportion (sample precision):
  `SE = √[ (CR * (1 - CR)) / N ]`
* **Z-Score (z)**: Standard deviations separating the two groups:
  `z = (CR_B - CR_A) / √[ SE_A² + SE_B² ]`
* **Z-Test**: Statistical test on a normal curve validating difference between variants.
* **P-Value (p)**: Probability of random chance (Rule: `p < 0.05` proves statistical significance).
* **Confidence Interval (95% CI)**: Estimated range of the true effect:
  `CI = (CR_B - CR_A) ± 1.96 * √[ SE_A² + SE_B² ]`
  *(Note: If the interval crosses zero, the test is inconclusive / statistical tie).*
"""

def safe_append(files, content):
    for filepath in files:
        if os.path.exists(filepath):
            with open(filepath, "r", encoding="utf-8") as f:
                text = f.read()
            if "Exposures (N)" not in text:
                with open(filepath, "a", encoding="utf-8") as f:
                    f.write(content)
                print(f"✅ Adicionado com sucesso no final de: {filepath}")
            else:
                print(f"ℹ️ Definições já existentes em: {filepath}")
        else:
            print(f"⚠️ Arquivo não encontrado: {filepath}")

safe_append(pt_files, pt_definitions)
safe_append(en_files, en_definitions)