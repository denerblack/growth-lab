import os

pt_path = "/home/dener/.picoclaw/workspace/skills/zuri/guia_growth_experiments.md"
en_path = "/home/dener/.picoclaw/workspace/skills/zuri/guide_growth_experiments.md"

pt_content = """
### **Teste z (z-test)**
O **Teste z** é o teste estatístico utilizado para avaliar se a diferença na taxa de conversão entre duas variantes (A e B) é real ou mero fruto do acaso. Ele calcula o *z-score* (medida de dispersão dos dados na curva normal em relação à hipótese nula) para derivar o *p-value*. Quando o p-value é < 0.05, validamos matematicamente a significância estatística de 95% do experimento.
"""

en_content = """
### **z-test (Two-Proportion z-test)**
The **z-test** is the statistical test used to evaluate whether the difference in conversion rates between two variants (A and B) is genuine or mere random noise. It computes the *z-score* (data dispersion on a normal distribution relative to the null hypothesis) to derive the *p-value*. When p-value < 0.05, we mathematically validate the experiment's 95% statistical significance.
"""

for path, content in [(pt_path, pt_content), (en_path, en_content)]:
    if os.path.exists(path):
        with open(path, "a", encoding="utf-8") as f:
            f.write(content)
        print(f"Updated {path}")
    else:
        print(f"File not found: {path}")