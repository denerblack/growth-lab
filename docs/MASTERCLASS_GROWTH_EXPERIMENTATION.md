# 🧪 Masterclass Definitiva: Experiments, Growth & A/B Testing

> Guia prático, rigoroso e visual desenhado para transformar você em um **Senior Growth Engineer**, dominando desde os fundamentos matemáticos estatísticos até a arquitetura de código no Ruby on Rails e as respostas de alto nível para entrevistas de engenharia de produto.

---

## 📑 Índice

1. [O Paradigma de Growth Engineering](#1-o-paradigma-de-growth-engineering)
2. [O Ciclo de Vida do Experimento Científico](#2-o-ciclo-de-vida-do-experimento-científico)
3. [Matemática e Estatística do Teste A/B](#3-matemática-e-estatística-do-teste-ab)
4. [Arquitetura de A/B Testing no Backend (Rails)](#4-arquitetura-de-ab-testing-no-backend-rails)
5. [Os 5 Pecados Capitais da Experimentação](#5-os-5-pecados-capitais-da-experimentação)
6. [Paradigmas: Frequentista vs. Bayesiano](#6-paradigmas-frequentista-vs-bayesiano)
7. [Conectando Teoria ao Código (`growth_lab`)](#7-conectando-teoria-ao-código-growth_lab)
8. [Simulado Sênior: Perguntas & Respostas](#8-simulado-sênior-perguntas--respostas)

---

## 1. O Paradigma de Growth Engineering

### 1.1 Software Engineer vs. Growth Engineer

No engenharia tradicional, o foco está na **entrega técnica da especificação** (escalabilidade, arquitetura limpa, cobertura de testes). Na engenharia de Growth, o código é um **meio para validar hipóteses comportamentais e mover métricas financeiras ou de engajamento**.

```mermaid
graph TD
    subgraph Engenharia Tradicional
        A1["Requisito de Produto"] --> B1["Arquitetura & Design"]
        B1 --> C1["Implementação / Código"]
        C1 --> D1["QA & Deploy"]
        D1 --> E1["Feature Lançada (Foco no Output)"]
    end

    subgraph Growth Engineering
        A2["Análise de Dados / Funil"] --> B2["Formulação de Hipótese"]
        B2 --> C2["Menor Experimento Viável (MVP/Flag)"]
        C2 --> D2["Instrumentação & Mensuração"]
        D2 --> E2["Avaliação Estatística"]
        E2 --> F2{"Significativo & Lift Positivo?"}
        F2 -- "Sim" --> G2["Scale & Rollout 100%"]
        F2 -- "Não" --> H2["Kill Feature & Gerar Aprendizado"]
    end
```

> [!IMPORTANT]
> **A Frase de Ouro de Growth:** *"Output não é Outcome. Escrever mil linhas de código para uma feature que ninguém usa ou que não altera a curva de retenção é um desperdício de engenharia."*

### 1.2 Funis vs. Growth Loops

Historicamente, o marketing via o produto como um funil linear (**AARRR - Pirate Funnel**):
* **Aquisição:** O visitante chega ao site.
* **Ativação:** O visitante experimenta o *"Aha Moment"* (ex: cria o 1º rastreio de tempo na Hubstaff).
* **Retenção:** O usuário volta no dia seguinte/semana seguinte.
* **Receita:** O usuário converte para o plano pago.
* **Recomendação (Referral):** O usuário convida um colega.

Hoje, produtos de hipercrescimento operam em **Growth Loops** (ciclos fechados onde o output de um ciclo gera o input do próximo):

```mermaid
flowchart LR
    Novo["Novo Usuário Entra"] --> Acao["Realiza Ação Causal (Ex: Convida Time)"]
    Acao --> Output["Gera Notificação / Link Externo"]
    Output --> Retorno["Novos Visitantes Chegam"]
    Retorno --> Novo
```

### 1.3 Taxonomia das Métricas

| Tipo de Métrica | Definição | Exemplo Prático (Hubstaff) |
| :--- | :--- | :--- |
| **North Star Metric (NSM)** | A métrica principal que reflete o valor total entregue aos clientes e a saúde de longo prazo da empresa. | *Horas totais rastreadas por times ativos por semana.* |
| **OMTM (One Metric That Matters)** | A métrica focada por um squad específico durante um ciclo curto (ex: trimestre). | *Taxa de conversão de Signup $\rightarrow$ Ativação no Dia 1.* |
| **Guardrail Metric** | Métrica de proteção que **não pode deteriorar** enquanto otimizamos a OMTM. | *Taxa de desinstalação do client desktop, tempo de carregamento da landing ou cancelamentos.* |
| **Proxy Metric** | Métrica de curto prazo altamente correlacionada com uma métrica de longo prazo difícil de medir rapidamente. | *Rastrear $\ge 4$ horas nos primeiros 3 dias (proxy para retenção em 6 meses).* |

---

## 2. O Ciclo de Vida do Experimento Científico

Um experimento rigoroso segue estritamente o método científico. Qualquer atalho invalida a inferência causal.

### 2.1 Formulação da Hipótese

Uma hipótese amadora diz: *"Mudar o botão para verde vai aumentar as vendas"*.  
Uma hipótese sênior estruturada segue a matriz:

> **Formato Padrão:** *"Acreditamos que **[Mudança Específica na UI/UX]** para **[Persona/Segmento]** resultará em **[Mudança Esperada na Métrica Primária]** porque **[Razão Psicológica ou Comportamental]**."*

**Exemplo Real:**  
*"Acreditamos que **exibir um widget flutuante com logos de clientes corporativos na página de checkout** para **usuários vindos de campanhas pagas** resultará em **um aumento de 10% na conversão de trial para pago**, porque **reduz a ansiedade de compra e fornece prova social imediata no momento de fricção financeira**."*

### 2.2 Framework de Priorização (ICE / RICE)

Como decidir qual experimento rodar primeiro quando o backlog tem 50 ideias?

$$\text{RICE Score} = \frac{\text{Reach (Alcance)} \times \text{Impact (Impacto)} \times \text{Confidence (Confiança)}}{\text{Effort (Esforço de Engenharia)}}$$

* **Reach:** Quantos usuários verão isso por mês? (ex: 10.000)
* **Impact:** Qual o ganho esperado? (3 = massivo, 2 = alto, 1 = médio, 0.5 = baixo)
* **Confidence:** Quanta evidência temos de que vai funcionar? (100% = dados empíricos anteriores, 80% = benchmarks de mercado, 50% = intuição)
* **Effort:** Pessoas-mês necessárias da engenharia. (ex: 0.5 meses)

---

## 3. Matemática e Estatística do Teste A/B

> [!WARNING]
> Entrevistadores de Growth vão testar se você entende a matemática por trás das gems ou se é apenas um "copiador de código". Domine os conceitos abaixo.

### 3.1 Hipótese Nula ($H_0$) e Alternativa ($H_1$)

* **Hipótese Nula ($H_0$):** Afirma que **não há diferença real** entre a Variante A (Controle) e a Variante B (Tratamento). Qualquer variação observada nas taxas é puro ruído aleatório.
* **Hipótese Alternativa ($H_1$):** Afirma que há uma diferença estatisticamente relevante causada pelo tratamento.

### 3.2 Os Tipos de Erro

```mermaid
quadrantChart
    title Matriz de Decisão Estatística
    x-axis "Realidade: H₀ é Verdadeira (Sem Efeito)" --> "Realidade: H₁ é Verdadeira (Efeito Real)"
    y-axis "Decisão: Aceitar H₀ (Não Shipar)" --> "Decisão: Rejeitar H₀ (Shipar B)"
    quadrant-1 "Poder Estatístico (1 - β) ✅"
    quadrant-2 "Erro Tipo I (Falso Positivo / α) ❌"
    quadrant-3 "Decisão Correta ✅"
    quadrant-4 "Erro Tipo II (Falso Negativo / β) ❌"
```

1. **Erro Tipo I ($\alpha$):** Shipar uma variante que na verdade é inútil (Falso Positivo). O padrão da indústria é tolerar no máximo **5%** ($\alpha = 0.05$).
2. **Erro Tipo II ($\beta$):** Descartar uma variante que na verdade trazia ganho real (Falso Negativo). O padrão é tolerar no máximo **20%** ($\beta = 0.20$). O **Poder Estatístico** é $1 - \beta = \mathbf{80\%}$.

### 3.3 O p-valor Desmistificado

> [!CAUTION]
> **Definição Errada (Mito):** *"O p-valor é a probabilidade da minha hipótese estar errada."*  
> **Definição Correta (Sênior):** *"O p-valor é a probabilidade de observarmos uma diferença tão grande ou maior do que a medida no experimento, **assumindo que a Hipótese Nula seja estritamente verdadeira**."*

Se o $p\text{-valor} = 0.03$, significa que há apenas 3% de chance de obtermos esse ganho por pura sorte. Como $0.03 < 0.05$, rejeitamos $H_0$ e declaramos o teste **estatisticamente significativo**.

### 3.4 MDE e Cálculo de Sample Size (Amostra)

O **MDE (Minimum Detectable Effect)** é o menor ganho percentual relativo que justifica o esforço de engenharia e complexidade do teste.

A relação matemática entre tamanho da amostra necessária ($N$) e o MDE é **inversamente quadrática**:

$$N \propto \frac{\sigma^2}{\text{MDE}^2}$$

O que isso significa na prática?
* Se você quer detectar um lift de **10%**, precisa de $\approx 3.800$ usuários por braço.
* Se você reduzir o MDE pela metade para detectar um lift sutil de **5%**, a amostra necessária não dobra: ela **quadruplica** para $\approx 15.200$ usuários!

> [!TIP]
> **Regra de bolso para entrevistas:** Se a taxa base de conversão é baixa (ex: 2%) e o MDE desejado é pequeno (ex: 5% relativo), o tempo necessário para coletar a amostra pode ser de meses. Nesses casos, o Growth Engineer propõe **testar em etapas superiores do funil** (onde o volume é maior) ou redefinir a proxy metric.

### 3.5 Z-Score e Intervalo de Confiança (IC 95%)

Para conversões binárias (clicou ou não clicou), calculamos o erro padrão agrupado (*pooled standard error*):

$$SE = \sqrt{p_{\text{pool}} (1 - p_{\text{pool}}) \left( \frac{1}{N_A} + \frac{1}{N_B} \right)}$$

Onde $p_{\text{pool}} = \frac{\text{Convergências}_A + \text{Convergências}_B}{N_A + N_B}$. O **z-score** é:

$$z = \frac{p_B - p_A}{SE}$$

O **Intervalo de Confiança de 95%** do Lift nos diz a faixa onde o verdadeiro ganho reside:

$$\text{IC}_{95\%} = \text{Lift} \pm \left(1.96 \times SE_{\text{lift}}\right)$$

* Se o intervalo calculando for **[+2.1%, +14.5%]**, o ganho é sólido (não toca no zero).
* Se o intervalo for **[-1.5%, +8.2%]**, o teste é **inconclusivo**, mesmo que a média dê +3.3%. O efeito real pode ser negativo!

---

## 4. Arquitetura de A/B Testing no Backend (Rails)

### 4.1 Separação Sagrada: Assignment vs. Exposure

Um dos maiores erros de engenharia em testes A/B é misturar a **atribuição** do usuário com a **exposição** visual.

```mermaid
sequenceDiagram
    participant U as Usuário (Navegador)
    participant C as Rails Controller
    participant M as Experiment Model
    participant DB as PostgreSQL (Events)

    U->>C: GET /pricing (Visita a página)
    C->>M: variant_for(visitor_id)
    M-->>C: Retorna "treatment" (Cálculo em Memória / SHA256)
    Note over C,M: ASSIGNMENT: Usuário foi categorizado, mas ainda não viu a tela!
    C->>C: Renderiza View HTML
    C-->>U: Envia HTML com Variante B
    Note over U: Viewport renderiza o componente B na tela
    U->>DB: POST /events (track: exposure)
    Note over DB: EXPOSURE: Denominador computado de verdade!
```

* **Assignment (Atribuição):** O cálculo algorítmico que decide que o `visitor_id: 9481` pertence à variante `treatment`.
* **Exposure (Exposição):** O momento exato em que os pixels da variante `treatment` entram no viewport do usuário. **Este é o denominador do teste.**
* **Conversion:** O evento de sucesso. **Este é o numerador.**

> [!CAUTION]
> **Erro Fatal de Entrevista:** Se você contar como denominador todo usuário *atribuído* (mesmo aquele que deu bounce antes da página renderizar), você dilui a taxa de conversão e gera um falso negativo estatístico!

### 4.2 Os 3 Padrões de Atribuição (*Bucket Assignment*)

#### Padrão 1: `rand()` em Memória (Ingênuo)
```ruby
def variant
  rand < 0.5 ? 'control' : 'treatment'
end
```
* **Por que é terrível:** Não é *sticky* (aderente). Se o usuário recarregar a página (F5), ele tem 50% de chance de mudar de variante, destruindo a experiência e invalidando os dados.

#### Padrão 2: Hashing Determinístico SHA256 (Padrão Sênior)
```ruby
# [experiment.rb](file:///home/dener/studies/live-coding-ror/growth_lab/app/models/experiment.rb)
def variant_for(identifier)
  digest = Digest::SHA256.hexdigest("#{id}:#{identifier}")
  bucket = digest.to_i(16) % 100
  bucket < 50 ? "control" : "treatment"
end
```
* **Por que é brilhante:**
  1. **Sticky Estável:** O mesmo `visitor_id` sempre produzirá exatamente o mesmo hash e cairá no mesmo bucket `0..99`.
  2. **Zero DB Latency:** Não requer nenhuma consulta (`SELECT` ou `INSERT`) no PostgreSQL durante o request de navegação. Idempotente e ultra-rápido.
  3. **Balanceamento Perfeito:** O algoritmo SHA256 distribui uniformemente os hashes, garantindo divisão próxima de 50/50 na lei dos grandes números.

#### Padrão 3: Tabela de Atribuição no Banco (Para Cross-Device)
Quando o teste exige que um usuário logado veja a mesma variante no celular, no desktop e no tablet, persistimos:
```sql
CREATE TABLE experiment_assignments (
    id BIGSERIAL PRIMARY KEY,
    experiment_id BIGINT REFERENCES experiments(id),
    user_id BIGINT REFERENCES users(id),
    variant VARCHAR(64) NOT NULL,
    created_at TIMESTAMP NOT NULL,
    UNIQUE(experiment_id, user_id)
);
```

### 4.3 Rollout Gradual & Kill Switch

Em produção, nunca ligamos um teste para 100% da base instantaneamente. Utilizamos Feature Flags (ex: gem **Flipper**) para gerenciar o tráfego:

1. **Canary 5%:** Ligamos para 5% do tráfego e monitoramos logs de erro e latência por 2 horas.
2. **Ramp-up 50%:** Expandimos o tráfego do experimento.
3. **Kill Switch:** Um circuito de emergência acionado automaticamente (ou por um clique) que força a variante `control` caso a métrica de guardrail (ex: erros 500) dispare acima de 1%.

---

## 5. Os 5 Pecados Capitais da Experimentação

Ao ser questionado sobre "como avaliar experimentos", o entrevistador espera que você liste proactively estas armadilhas:

### 1. O Problema do Peeking (*Olhadinha Antecipada*)
* **O Erro:** O gerente de produto abre o dashboard no Dia 2, vê $p = 0.04$ e grita: *"Ganhamos! Pode desligar e shipar!"*.
* **A Matemática:** Testes estatísticos clássicos assumem o tamanho da amostra ($N$) fixado a priori. Espiar os dados continuamente e parar no primeiro pico de significância eleva a taxa real de Falsos Positivos de 5% para mais de **30%** devido à variância inicial aleatória.
* **A Solução:** Fixar a data de término e não tomar decisões antes, OU implementar **Sequential Testing (mSPRT / Teste Sequencial de Proporções)**.

### 2. SRM (*Sample Ratio Mismatch*)
* **O Erro:** Você planejou um teste 50% Controle / 50% Tratamento. Ao fim de uma semana, tem 10.000 exposições no Controle e 8.500 no Tratamento.
* **O Diagnóstico:** Houve **SRM**. Isso indica um bug grave de engenharia (ex: a página da Variante B dá timeout em navegadores Safari antigos, ou redirecionamentos caem no filtro de ad-blockers). **O teste está completamente invalidado.**
* **Como testar:** Roda-se um teste **Qui-Quadrado ($\chi^2$) de Aderência** comparando a contagem observada com a esperada. Se $p_{\text{srm}} < 0.001$, aborte o teste e investigue os logs.

### 3. Efeito Novidade (*Novelty Effect*) & Viés Semanal
* **O Erro:** Lançar uma nova UI na segunda-feira e encerrar na quinta-feira.
* **A Realidade:** Usuários veteranos costumam clicar em botões novos por pura curiosidade inicial (Efeito Novidade), inflando a conversão nos primeiros dias. Além disso, o comportamento B2B na terça-feira é radicalmente diferente do domingo.
* **A Solução:** Todo experimento deve rodar por **pelo menos 1 a 2 ciclos semanais completos (7 ou 14 dias)**.

### 4. Problema de Múltiplas Comparações
* **O Erro:** Testar 1 Variante Controle contra 5 Variantes de Tratamento (A vs B, C, D, E, F) com $\alpha = 0.05$.
* **A Matemática:** A probabilidade de pelo menos uma dar positivo por puro azar é $1 - (1 - 0.05)^5 \approx \mathbf{22.6\%}$.
* **A Solução:** Aplicar a **Correção de Bonferroni** (dividir o nível de significância pelo número de comparações: $\alpha_{\text{novo}} = \frac{0.05}{5} = 0.01$).

### 5. Canibalização / Interferência entre Experimentos
* **O Erro:** Rodar o *Experimento X* (muda cor do CTA no carrinho) e o *Experimento Y* (muda o cupom de desconto no carrinho) simultaneamente na mesma base sem isolamento.
* **A Solução:** Usar **Camadas Ortogonais (*Mutually Exclusive Layers*)**, onde o hash de atribuição do experimento Y utiliza um salt independente, ou segmentar mutuamente as bases.

---

## 6. Paradigmas: Frequentista vs. Bayesiano

| Característica | Abordagem Frequentista (z-test clássico) | Abordagem Bayesiana (ex: gem `field_test`) |
| :--- | :--- | :--- |
| **Pergunta respondida** | *"Qual a chance de obtermos esse dado se H₀ for verdadeira?"* | *"Qual a probabilidade direta de B ser melhor que A?"* |
| **Saída típica** | $p\text{-valor} = 0.03$, $\text{IC} = [+2\%, +10\%]$ | *"94.2% de chance da Variante B ser superior."* |
| **Sensibilidade ao Peeking** | **Altíssima** (exige tamanho de amostra fixo). | **Baixa** (permite atualizar crenças continuamente). |
| **Conceito Base** | Frequência de eventos no limite infinito. | Distribuição de Probabilidade Atualizada (Prior $\rightarrow$ Posterior). |
| **Comunicação com Stakeholders** | Difícil e contra-intuitiva. | **Extremamente clara e executável para executivos.** |

---

## 7. Conectando Teoria ao Código (`growth_lab`)

No seu projeto local de preparação para a Hubstaff, a arquitetura está limpa e reflete exatamente o padrão sênior:

1. **Model de Experimento ([experiment.rb](file:///home/dener/studies/live-coding-ror/growth_lab/app/models/experiment.rb)):**
   * Implementa o hashing SHA256 determinístico em `variant_for`.
   * Possui o método `track(kind, ...)` garantindo a gravação idempotente no banco com índices únicos compostos `(experiment_id, visitor_id, kind)` no model `Event`.

2. **Motor Estatístico ([experiment_stats.rb](file:///home/dener/studies/live-coding-ror/growth_lab/app/services/experiment_stats.rb)):**
   * Encapsula a matemática frequentista pura.
   * Calcula as taxas brutas, o lift relativo, o z-score e computa a aproximação da função de distribuição acumulada normal (`normal_cdf`) para derivar o $p$-valor bicaudal exato sem depender de bibliotecas externas pesadas em C/R.

3. **Tempo Real com Hotwire ([show.html.erb](file:///home/dener/studies/live-coding-ror/growth_lab/app/views/experiments/show.html.erb)):**
   * O model `Event` dispara callbacks `after_create_commit` fazendo broadcast via WebSockets (`broadcast_replace_to`).
   * A ilha reativa em **Vue.js** é montada escutando o evento `turbo:load`, recebendo o payload serializado em JSON diretamente do Rails.

---

## 8. Simulado Sênior: Perguntas & Respostas

Abaixo estão as respostas definitivas no padrão **STAR / Deep Engineering** para você dominar a entrevista técnica da Hubstaff:

> ### Q1: "Como você desenharia a arquitetura de tracking de um teste A/B para uma página de altíssimo tráfego (ex: 5.000 req/s)?"

**Resposta Sênior:**  
*"Para um volume de 5k req/s, o gargalo principal seria a escrita transacional de eventos no banco relacional. Minha abordagem teria três pilares:*
1. **Assignment Stateless na Borda:** A atribuição da variante seria feita no próprio edge/CDN (ex: Cloudflare Workers ou no middleware Rack do Rails) usando hashing SHA256 determinístico sobre o `visitor_id`. Isso garante latência zero e nenhuma consulta ao banco de dados para decidir a tela.
2. **Desacoplamento de Tracking (Assíncrono):** No cliente, o tracking de exposure não faria um POST bloqueante para o Rails. Ele utilizaria a API `navigator.sendBeacon()` no JavaScript, enviando um payload leve para um coletor assíncrono (ex: AWS Kinesis, Kafka ou um endpoint Rails otimizado empurrando para o Sidekiq/Redis em memória).
3. **Agregação em Batch:** Em vez de fazer um `INSERT` no PostgreSQL para cada pageview, um worker em background faria consolidações em batch a cada 10 segundos, atualizando contadores incrementais (`UPDATE experiment_counters SET exposures = exposures + X`), eliminando a contenção de lock na tabela de eventos."*

---

> ### Q2: "Um teste A/B rodou por 5 dias. A Variante B apresentou um Lift de +18% na conversão com p-valor de 0.02. O Product Manager quer lançar hoje. O que você faz?"

**Resposta Sênior:**  
*"Minha resposta imediata seria: **pausa, vamos validar a integridade do teste antes de apertar o botão**. Eu verificaria quatro pontos críticos:*
1. **Tamanho de Amostra e Poder:** 5 dias foram suficientes para atingir o tamanho de amostra ($N$) calculado a priori no design do experimento? Se a amostra esperada era 50 mil e temos apenas 8 mil, esse p-valor de 0.02 tem alta probabilidade de ser um falso positivo gerado pelo peeking problem.
2. **Ciclo Sazonal Completo:** 5 dias não cobrem uma semana inteira. Se começamos na segunda e estamos na sexta, não capturamos o comportamento dos usuários no fim de semana. O teste precisa rodar no mínimo 7 ou 14 dias completos.
3. **Checagem de SRM:** Verificaria o split bruto de exposições. Se era pra ser 50/50 e temos 60% no Controle e 40% na Variante B, houve SRM. O resultado de +18% é inválido estatisticamente.
4. **Métricas de Guardrail:** O lift na conversão veio às custas de quê? Verificaria se a latência da página aumentou, se a taxa de erros no checkout subiu ou se o tempo de permanência despencou. Se os guardrails estiverem intactos e os itens anteriores validados, aí sim aprovo o rollout gradual para 25% $\rightarrow$ 100%."*

---

> ### Q3: "Por que você escolheu usar Hotwire com uma ilha Vue.js no Growth Lab em vez de construir uma SPA completa em Next.js?"

**Resposta Sênior:**  
*"Como Growth Engineer, meu principal ativo é a **velocidade de iteração**. Construir uma SPA desacoplada adiciona complexidade acidental considerável: duplicação de validações de estado, sincronização de cache via REST/GraphQL, overhead de bundle JS no client e fricção em SEO e Core Web Vitals na aquisição top-of-funnel.*

*Com Rails 8 + Hotwire (Turbo Drive e Frames), recebo uma experiência de SPA gratuita com navegação sub-100ms renderizada no servidor, escrevendo apenas HTML e Ruby. No entanto, dashboards de avaliação de A/B tests possuem gráficos dinâmicos complexos e alta interatividade no cliente. Nesses retângulos específicos da tela, utilizo o padrão de **Micro-Frontends / Ilhas**, montando um componente isolado do **Vue.js** via `turbo:load`. Isso me dá o melhor dos dois mundos: a simplicidade monolítica produtiva do Rails no funil inteiro e a reatividade granular do Vue exatamente onde a UI exige."*
