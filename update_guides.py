import os
import shutil

src_dir = "/home/dener/.picoclaw/workspace/skills/zuri"
target_dir = "/home/dener/studies/live-coding-ror/growth_lab"
os.makedirs(target_dir, exist_ok=True)

formulas = {
    "guia_growth_experiments.md": """
## Glossário Exato de Engenharia de Growth (Fórmulas & Estatística)

* **Exposures (N)**: Total de visitantes expostos à variante *(contagem bruta)*.
* **Conversions (C)**: Total de visitantes que realizaram a ação *(contagem bruta)*.
* **Conversion Rate (CR)**: A taxa de sucesso do grupo (`CR = C / N`).
* **Lift**: Ganho percentual relativo da Variante sobre o Controle (`Lift = ((CR_B - CR_A) / CR_A) * 100`).
* **Standard Error (SE)**: Mede a precisão da amostra (`SE = √[(CR * (1 - CR)) / N]`).
* **Z-Score (z)**: Desvios padrão entre os grupos (`z = (CR_B - CR_A) / √[SE_A² + SE_B²]`).
* **P-Value (p)**: Probabilidade de ser acaso. Regra de ouro: **p < 0.05** = significância comprovada!
* **Intervalo de Confiança (IC 95%)**: Faixa provável do ganho (`IC = (CR_B - CR_A) ± 1.96 * √[SE_A² + SE_B²]`). Se cruzar zero, é inconclusivo.
""",
    "guide_growth_experiments.md": """
## Exact Growth Engineering Glossary (Formulas & Statistics)

* **Exposures (N)**: Total visitors exposed to the variant *(raw count)*.
* **Conversions (C)**: Total visitors who performed the action *(raw count)*.
* **Conversion Rate (CR)**: Success rate of the group (`CR = C / N`).
* **Lift**: Relative percentage gain over Control (`Lift = ((CR_B - CR_A) / CR_A) * 100`).
* **Standard Error (SE)**: Measures sample precision (`SE = √[(CR * (1 - CR)) / N]`).
* **Z-Score (z)**: Standard deviations separating groups (`z = (CR_B - CR_A) / √[SE_A² + SE_B²]`).
* **P-Value (p)**: Probability of random chance. Golden rule: **p < 0.05** = proven statistical significance!
* **Confidence Interval (95% CI)**: Likely range of lift (`CI = (CR_B - CR_A) ± 1.96 * √[SE_A² + SE_B²]`). If it crosses zero, it's inconclusive.
"""
}

for fname, content in formulas.items():
    src_path = os.path.join(src_dir, fname)
    target_path = os.path.join(target_dir, fname)
    
    if os.path.exists(src_path):
        with open(src_path, "r", encoding="utf-8") as f:
            text = f.read()
        if "Glossário Exato de Engenharia de Growth" not in text and "Exact Growth Engineering Glossary" not in text:
            with open(src_path, "a", encoding="utf-8") as f:
                f.write("\n" + content)
        shutil.copy2(src_path, target_path)
        print(f"Updated {src_path} and copied to {target_path}")
    else:
        with open(target_path, "a", encoding="utf-8") as f:
            f.write("\n" + content)
        print(f"Saved directly to {target_path}")