# 📖 Bíblia Definitiva de Growth Engineering & Testes A/B
*Guia Técnico de Referência — Senior Product Engineer (Growth Team) @ Hubstaff*
*Repositório de Prática:* `growth_lab` (Ruby on Rails 8)

---

## 1. Fundamentos e Conceitos de Experimentação

### 🎯 Hipótese (Hypothesis)
Uma hipótese de Growth não é um "chute", mas uma formulação estruturada, falsificável e orientada a impacto comercial.
**Estrutura Padrão:**
> *"Se [implementarmos a mudança X para a persona Y], então [observaremos a métrica Z subir/descer em W%], porque [racional comportamental/psicológico]."*
* **Exemplo no `growth_lab`:** *"Se reduzirmos os campos do formulário de signup no onboarding guiado de 5 para 2, então a taxa de conversão (CR) subirá em 15%, porque reduzimos o atrito cognitivo inicial."*

### ⚠️ SRM (Sample Ratio Mismatch)
Ocorre quando a distribuição real de tráfego entre Controle (A) e Variante (B) diverge significativamente da proporção configurada (ex: configurado 50/50, mas chegam 55% no A e 45% no B).
* **Causas Comuns em Engenharia:** Bugs no motor de atribuição, redirecionamentos assíncronos que causam queda antes do track, bots enviesados ou latência no carregamento de scripts client-side.
* **Impacto:** Invalida completamente o teste. Se há SRM, os dados estão corrompidos e qualquer cálculo de valor-p ou Lift é enviesado.

### 🛡️ Guardrail Metrics (Métricas de Guarda-Corpo)
Métricas críticas de saúde do negócio ou do sistema que **não podem sofrer degradação** durante a busca pelo aumento da métrica principal do teste.
* **Exemplo:** Em um teste para aumentar cliques no botão de *Upgrade* (Métrica Alvo), a taxa de cancelamento (*Churn*), tempo de carregamento da página (*Latency*) e número de tickets de erro (*Error Rate*) são Guardrail Metrics. Se o Lift for +20% mas o Churn subir +10%, o experimento é reprovado.

### 📏 MDE (Minimum Detectable Effect)
O menor ganho percentual (*Lift*) que o experimento é configurado para detectar com significância estatística.
* **Relação com Amostragem:** Quanto menor o MDE desejado (ex: detectar ganho de +1%), **exponencialmente maior** deverá ser a amostra ($N$) e o tempo de duração do teste. Tentar detectar micro-impactos em páginas com pouco tráfego leva a testes intermináveis.

### 👀 Peeking Problem (Problema de Espiar)
O erro gravíssimo de acompanhar o valor-p diariamente e **encerrar o teste precocemente** assim que a significância bate $p < 0.05$.
* **Explicação Matemática:** Devido à volatilidade inicial das amostras, um teste quase sempre cruza a linha de significância por puro acaso nas primeiras horas/dias (falso positivo). O tamanho da amostra deve ser fixado *a priori* e analisado apenas no encerramento.

---

## 2. Glossário Estatístico & Fórmulas Exatas

Para validar um Teste A/B comparando duas proporções (Taxas de Conversão), utilizamos o **Teste Z para Duas Proporções** (*Two-Proportion Z-Test*).

### 📊 Contagens e Taxas
* **Exposures ($N$):** Volume total de visitantes únicos expostos à variante.
* **Conversions ($C$):** Volume total de visitantes que completaram o evento de conversão.
* **Conversion Rate ($CR$):**
  $$CR = \frac{C}{N}$$

### 🚀 Lift (Ganho Relativo)
O ganho percentual da Variante ($B$) em relação ao Controle ($A$):
$$Lift = \left( \frac{CR_B - CR_A}{CR_A} \right) \times 100$$

### 📉 Standard Error ($SE$ - Erro Padrão)
Mede a precisão da estimativa da taxa de conversão amostral. Para uma proporção binária:
$$SE = \sqrt{\frac{CR \cdot (1 - CR)}{N}}$$

O erro padrão combinado da diferença entre os dois grupos ($SE_{diff}$) é:
$$SE_{diff} = \sqrt{SE_A^2 + SE_B^2} = \sqrt{\frac{CR_A(1-CR_A)}{N_A} + \frac{CR_B(1-CR_B)}{N_B}}$$

### ⚖️ Z-Score ($z$)
Quantos desvios padrão a diferença observada entre as variantes está distante da hipótese nula de igualdade:
$$z = \frac{CR_B - CR_A}{SE_{diff}}$$

### 🎲 P-Value ($p$)
A probabilidade de obter uma diferença igual ou mais extrema que a observada, assumindo que a Hipótese Nula ($H_0: CR_A = CR_B$) seja verdadeira.
* **Regra de Ouro ($p < 0.05$):** Significa que há menos de 5% de chance do resultado ser obra do acaso (Nível de Confiança de 95%). Rejeitamos $H_0$ e declaramos vencedor.

### 🎯 Intervalo de Confiança ($IC_{95\%}$)
A faixa de valores onde a verdadeira diferença de conversão se encontra com 95% de probabilidade ($Z_{\alpha/2} \approx 1.96$):

$$IC_{95\%} = (CR_B - CR_A) \pm 1.96 \cdot SE_{diff}$$

#### 🛑 Matemática do Empate Técnico (Por que cruzar o zero invalida?)
O limite inferior ($L_{inf}$) e superior ($L_{sup}$) do intervalo representam os cenários extremos plausíveis.
* **Cenário A (Vencedor Claro):** $IC = [+1.2\%, +4.8\%]$. Ambos os limites são positivos. A variante $B$ é estritamente superior.
* **Cenário B (Inconclusivo / Cruza o Zero):** $IC = [-0.8\%, +3.2\%]$.
  O zero ($0.0\%$) está contido dentro do intervalo. Isso significa que, dentro dos 95% de probabilidade, existe o cenário plausível onde a diferença real é **negativa** (piorou), **nula** (nenhum impacto) ou **positiva**. Como a matemática não consegue descartar o efeito nulo ou negativo, o teste é **estatisticamente inconclusivo**.

---

## 3. Engenharia & Arquitetura de Software no Rails 8 (`growth_lab`)

### ⚙️ Motor de Atribuição Determinística (Sticky via SHA256)
Em vez de fazer *lookup* no banco de dados a cada requisição de visitante para checar qual variante ele viu (gerando gargalo $N+1$ e destruindo o cache de borda), o `growth_lab` calcula a atribuição de forma puramente matemática.

**Lógica de Implementação:**
```ruby
module Experimentation
  class BucketingService
    def self.assign(visitor_id, experiment_slug, traffic_split = 0.5)
      raw_string = "#{visitor_id}:#{experiment_slug}"
      hash_value = Digest::SHA256.hexdigest(raw_string)
      
      # Converte os primeiros 8 caracteres hex para inteiro (32-bit)
      integer_value = hash_value[0..7].to_i(16)
      normalized = integer_value.to_f / 0xffffffff
      
      normalized < traffic_split ? :control : :variant
    end
  end
end
```
* **Vantagem Arquitetural:** Zero consultas ao PostgreSQL no *middleware*. O mesmo `visitor_id` sempre cairá no mesmo bucket em qualquer instância ou *worker* Kamal.

### 📥 Ingestão de Eventos (High-Throughput)
Para não travar as threads do *Puma* durante o tracking:
1. O *frontend* dispara requisições assíncronas via **Stimulus** (`navigator.sendBeacon` ou `fetch` non-blocking).
2. O controller enfileira o evento no **Solid Queue** (armazenado no PostgreSQL via threads em background).
3. Jobs assíncronos consolidam as contagens brutas nas tabelas de agregação com *upserts* atômicos (`ON CONFLICT DO UPDATE`).

### ⚡ Reatividade no Dashboard via Hotwire/Turbo
O painel em `http://localhost:3000` reflete métricas vivas sem *bundlers* complexos (React-free):
```ruby
class Experiment < ApplicationRecord
  after_update_commit -> {
    broadcast_replace_to "experiments_dashboard",
                         target: "dom_id(self, :metrics)",
                         partial: "experiments/metrics",
                         locals: { experiment: self }
  }
end
```
* O navegador recebe o fragmento HTML renderizado via *WebSocket* (Action Cable / Solid Cable) e atualiza exclusivamente os cards de métricas em tempo real.