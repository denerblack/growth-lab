# Engenharia de Growth & Experimentação em Escala: O Guia Definitivo do Staff Engineer

> **Autor**: Staff Growth Engineer (@growth_lab)  
> **Stack de Referência**: Ruby on Rails 8, PostgreSQL, Hotwire (Turbo Streams & Stimulus), Tailwind CSS v4  
> **Escopo**: Documentação Arquitetural, Matemática Estatística e Boas Práticas de Engenharia de Produto

---

## Sumário Executivo

A disciplina de **Growth Engineering** diferencia-se da engenharia de software tradicional pela sua métrica de sucesso: não construímos apenas funcionalidades que cumprem especificações técnicas; construímos **sistemas de experimentação científicos** desenhados para descobrir, com precisão matemática e agilidade de execução, alavancas de crescimento sustentável para o negócio.

Este documento técnico formaliza os três pilares indispensáveis para a atuação em nível Senior/Staff:
1. **Rigor Conceitual**: Blindagem contra vieses cognitivos e falhas amostrais.
2. **Estatística Frequentista Aplicada**: Modelagem exata de significância e intervalos de confiança em formato 100% legível.
3. **Arquitetura de Software de Altíssima Performance**: Implementação de motores de atribuição determinística no Edge e reatividade assíncrona sem gargalos de I/O.

---

## Parte 1: Fundamentos e Conceitos Críticos

```mermaid
mindmap
  root((Growth Engineering))
    Conceitos
      Hipótese Estruturada
      MDE
    Guardiões do Teste
      SRM Sample Ratio Mismatch
      Guardrail Metrics
    Armadilhas
      Peeking Problem
      Falso Positivo Erro Tipo I
```

### 1.1 Hipótese Estruturada e Testável

Uma hipótese de engenharia de crescimento não é um palpite solto (*"Acho que o botão verde vai converter mais"*). É um contrato rigoroso entre engenharia, produto e ciência de dados. Deve seguir obrigatoriamente a sintaxe estruturada:

> **"Se implementarmos [Mudança Técnica/UI], então a [Métrica Primária] sofrerá uma variação de [Δ%], porque [Mecanismo Comportamental/Redução de Atrito]."**

*Exemplo no repositório:*
> *"Se unificarmos endereço e pagamento na mesma etapa (Checkout One-Page), a taxa de `checkout_completed` aumentará em +15%, porque eliminamos a latência cognitiva e o tempo de carregamento entre duas transições de página."*

---

### 1.2 SRM (Sample Ratio Mismatch) — O Assassino Silencioso

O **SRM** ocorre quando a proporção observada de usuários atribuídos às variantes difere estatisticamente da proporção teórica configurada (ex: configuramos 50/50, mas o banco registra 52.4% no Controle e 47.6% no Tratamento).

> [!CAUTION]
> **A presença de SRM invalida sumariamente qualquer conclusão estatística do teste A/B.** Um p-valor maravilhoso em um teste com SRM geralmente indica um bug de engenharia, não uma vitória do produto.

#### Principais Causas de SRM na Engenharia:
1. **Redirecionamento com Latência (Flicker/Redirects)**: Usuários com conexões lentas abortam a requisição antes do redirecionamento JS para a página de Tratamento ser concluído.
2. **Filtragem de Bots Assimétrica**: Crawlers executam o JS do Controle mas falham ao carregar pacotes assíncronos da variante.
3. **Exceções Condicionais (Bugs no Tratamento)**: Um erro `500 Internal Server Error` que ocorre apenas no código da variante impede o registro do evento de `exposure`.

#### Teste Estatístico de SRM (Qui-Quadrado X²):
Para validar se o desvio amostral é mero ruído aleatório ou um SRM estrutural, aplicamos o teste Qui-Quadrado (X²) explicito:

```text
               (Observado - Esperado)²
Qui-Quadrado = Σ ───────────────────────
                      Esperado
```

Ou em notação linear de engenharia:
```text
Qui-Quadrado = [ (N_controle - N_esperado)² / N_esperado ] + [ (N_tratamento - N_esperado)² / N_esperado ]
```

Se o p-valor associado a este resultado for **< 0.001**, abortamos o experimento imediatamente para depuração de infraestrutura.

---

### 1.3 Guardrail Metrics (Métricas de Contenção)

Enquanto a **Métrica Primária** mede o objetivo direto do experimento, as **Guardrail Metrics** protegem a saúde sistêmica do ecossistema e a experiência global do cliente.

```mermaid
flowchart LR
    subgraph Experimento
    A[Alavanca de Growth] -->|Impulsiona| B((Métrica Primária<br>ex: +20% Checkouts))
    end
    subgraph Guardrails
    A -->|Monitora| C[Latência TP99 < 200ms]
    A -->|Monitora| D[Taxa Erro 5xx < 0.01%]
    A -->|Monitora| E[Tickets Suporte / Churn]
    end
    B --> F{Decisão de Ship}
    C --> F
    D --> F
    E --> F
    F -->|Aprovado| G[Rollout 100%]
    F -->|Violou Guardrail| H[Rollout Vetoado / Rollback]
```

**Regra de Ouro da Engenharia de Produto**:
```text
Maximizar (Ganho na Métrica Primária) desde que (Regressão na Guardrail) <= 0
```

Se uma nova tela dobra a taxa de conversão, mas aumenta a latência TP99 de 150ms para 1.2s ou eleva a taxa de cancelamento em 3%, o *ship* é sumariamente vetado.

---

### 1.4 MDE (Minimum Detectable Effect)

O **MDE** é a menor variação percentual na métrica primária que justifica, do ponto de vista econômico e técnico, a adoção definitiva da nova variante. 

O MDE determina matematicamente o **Tamanho Amostral (N)** necessário por variante antes do início do teste:

```text
     16 × Variância
N ≈ ────────────────
         MDE²
```
*(Onde para proporções: Variância = p × (1 - p))*

*Implicação de Engenharia*: Tentar detectar um MDE minúsculo (0.5%) em um site com pouco tráfego exigirá meses de coleta. O engenheiro de growth utiliza o cálculo do MDE para dimensionar o *Runtime* máximo do experimento e evitar desperdício de recursos computacionais.

---

### 1.5 O Problema da Espiada (Peeking Problem)

Na estatística frequentista tradicional, o limiar de 5% assume que você inspecionará o resultado **uma única vez**, exatamente no final do tamanho amostral planejado N.

> [!WARNING]
> **Olhar o dashboard atualizando a cada hora e parar o teste no segundo em que p < 0.05 destrói a validade matemática do teste.**

#### A Matemática do Falso Positivo:
Se você realiza `k` inspeções independentes durante a vida do experimento, a probabilidade real de cometer um **Erro Tipo I** (falso positivo) não é 5%, mas sim:

```text
Erro Tipo I Real = 1 - (1 - 0.05)^k
```

* Para `k = 5` espiadas: `Erro Real ≈ 22.6%`
* Para `k = 10` espiadas: `Erro Real ≈ 40.1%`

**Soluções Implementadas por Staff Engineers**:
1. **Blindagem de UI**: Omitir o p-valor e o veredito de significância até que a barra de progresso de amostras atinja 100%.
2. **Testes Sequenciais (Sequential A/B Testing)**: Utilizar curvas de gastos de alfa (*O'Brien-Fleming Alpha Spending Functions*), que exigem p-valores extremamente rigorosos (`p < 0.0001`) no início da coleta e vão relaxando até `0.05` no final.

---

## Parte 2: Glossário Estatístico com Fórmulas Exatas

Este glossário detalha o motor estatístico implementado no arquivo [`app/services/experiment_stats.rb`](file:///home/dener/studies/live-coding-ror/growth_lab/app/services/experiment_stats.rb) com formatação limpa e estruturada.

### 2.1 Taxa de Conversão (CR)

A taxa de conversão amostral é a estimativa pontual da proporção populacional:

```text
CR = Conversões / Exposições
```

* **Conversões** (Numerador: visitantes que realizaram o evento chave).
* **Exposições** (Denominador: visitantes que foram de fato expostos à variante).

---

### 2.2 Lift Relativo

O ganho percentual da variante de tratamento sobre a linha de base (Controle):

```text
        CR_tratamento - CR_controle
Lift = ─────────────────────────────
                CR_controle
```

---

### 2.3 Erro Padrão Combinado (SE_pool)

Para testar a hipótese de diferença nula, assumimos sob a proporção combinada (`p_pool`) que ambas as amostras vêm da mesma população:

```text
          Conversões_controle + Conversões_tratamento
p_pool = ─────────────────────────────────────────────
          Exposições_controle + Exposições_tratamento
```

A variância da amostragem da diferença entre duas proporções é dada por:

```text
SE_pool = √ [ p_pool × (1 - p_pool) × ( (1 / Exp_controle) + (1 / Exp_tratamento) ) ]
```

---

### 2.4 Z-Score (Estatística de Teste)

O número de desvios padrão que separa a diferença observada da diferença nula esperada:

```text
            CR_tratamento - CR_controle
Z-Score = ───────────────────────────────
                     SE_pool
```

---

### 2.5 P-Value (p) — Teste Bicaudal

O **p-valor** representa a probabilidade de observar uma diferença tão extrema quanto a nossa (ou maior), assumindo que não exista diferença real entre as variantes.

```text
p-valor = 2 × [ 1 - CDF_Normal( |Z-Score| ) ]
```

*(Onde `CDF_Normal` é a Função de Distribuição Acumulada da normal padrão).*

> [!IMPORTANT]
> **A Regra de Ouro (p < 0.05)**: Se `p = 0.012`, significa que há apenas 1.2% de chance de aquele Lift ter ocorrido por puro ruído aleatório. Como 1.2% < 5%, declaramos o teste **Estatisticamente Significativo**.

---

### 2.6 Intervalo de Confiança 95% da Diferença (IC 95%)

Diferentemente do Z-Score, o Intervalo de Confiança estima a margem de erro real do tamanho do efeito sem assumir variâncias idênticas (*Unpooled Standard Error*):

```text
SE_diferença = √ [ (CR_ctrl × (1 - CR_ctrl) / Exp_ctrl) + (CR_treat × (1 - CR_treat) / Exp_treat) ]

IC 95% = (CR_treat - CR_ctrl) ± (1.96 × SE_diferença)
```

#### Demonstração Matemática Crítica: Por que cruzar o zero torna o teste inconclusivo?

Seja `Diferença = CR_tratamento - CR_controle` o efeito real no negócio. O intervalo `IC 95% = [Limite_inferior, Limite_superior]` define a margem de erro onde o resultado real reside com 95% de certeza.

1. **Cenário A (Vencedor Conclusivo)**: `IC 95% = [+0.02, +0.08]`  
   Ambos os limites são estritamente positivos (`Limite_inferior > 0`). Com 95% de certeza, a nova tela converte entre 2% e 8% **a mais** que a antiga. Vitória confirmada!

2. **Cenário B (Perdedor Conclusivo)**: `IC 95% = [-0.07, -0.01]`  
   Ambos os limites são estritamente negativos (`Limite_superior < 0`). O tratamento destrói conversão. Derrota confirmada.

3. **Cenário C (O Teste Inconclusivo / Cruza o Zero)**: `IC 95% = [-0.02, +0.06]`  
   Temos `Limite_inferior < 0` e `Limite_superior > 0`. 

   ```
   <-- Pior para o negócio --- | --- Melhor para o negócio -->
   =========== [ -0.02 ########### 0 ########### +0.06 ] ===========
                                   ^
                     Diferença Nula (Efeito Zero)
   ```

   **Análise Matemática**:
   Como o número exatamente igual a `0` (`Diferença = 0`) está dentro do colchete `[-0.02, +0.06]`, a hipótese de que **a mudança não teve efeito absolutamente nenhum** é 100% plausível. 
   
   Mais perigoso ainda: a ponta inferior ser `-0.02` indica que existe risco de você aprovar uma alteração que vai **reduzir** o faturamento em 2%. Logo, matematicamente, a incerteza domina o sinal. O teste recebe o carimbo de **Inconclusivo**.

---

## Parte 3: Engenharia & Arquitetura de Software no Rails 8 (`growth_lab`)

A matemática estatística só gera valor quando acoplada a uma infraestrutura resiliente. Abaixo dissecamos a arquitetura do projeto `growth_lab`.

```mermaid
sequenceDiagram
    autonumber
    actor Visitante
    participant CDN as Edge / Browser
    participant Controller as LandingsController
    participant Model as Experiment Model
    participant DB as PostgreSQL DB
    participant Turbo as Hotwire ActionCable

    Visitante->>Controller: GET /experiments/15/landing (Cookie: visitor_id)
    Controller->>Model: variant_for(visitor_id)
    Note over Model: SHA256("15:visitor_id") % 100<br>Executado 100% em memória (0ms DB)
    Model-->>Controller: retorna "treatment"
    Controller->>Model: record_exposure!(visitor_id, "treatment")
    Model->>DB: INSERT INTO events (kind='exposure')
    Note over DB: ON CONFLICT DO NOTHING<br>(Índice Único impede duplicatas)
    DB-->>Model: Commit

    Visitante->>Controller: POST /experiments/15/landing/convert
    Controller->>Model: record_conversion!(visitor_id)
    Model->>DB: SELECT 1 FROM events WHERE kind='exposure'
    Note over Model: Guardrail de Fatos:<br>Só converte quem possui exposure
    Model->>DB: INSERT INTO events (kind='checkout_completed')
    DB-->>Model: Commit

    Note over Model: Hook after_create_commit :broadcast_stats
    Model->>Turbo: broadcast_replace_to("experiment_stats")
    Turbo-->>CDN: WebSocket Push (HTML pré-renderizado)
    CDN-->>Visitante: Dashboard atualiza gráficos live!
```

---

### 3.1 Motor de Atribuição Determinística & Sticky no Edge

Em arquiteturas ingênuas, atribuir um visitante a uma variante A/B requer um `SELECT` no banco para checar se ele já entrou no teste, seguido de um `INSERT` ou `UPDATE`. Sob tráfego intenso (ex: Black Friday com 50.000 req/s), isso derruba o banco de dados.

No projeto `growth_lab`, resolvemos isso com **Hashing Criptográfico Estável** no arquivo [`app/models/experiment.rb`](file:///home/dener/studies/live-coding-ror/growth_lab/app/models/experiment.rb#L16-L20):

```ruby
def variant_for(visitor_id)
  digest = Digest::SHA256.hexdigest("#{id}:#{visitor_id}")
  bucket = digest[0, 8].to_i(16) % 100 # Transforma os 8 primeiros hex em inteiro de 0 a 99
  bucket < 50 ? "control" : "treatment"
end
```

#### Por que esta é uma solução nível Staff?
1. **Zero I/O**: O cálculo ocorre em nanossegundos na CPU da thread web ou até mesmo no Edge Cloudflare/Fastly antes de bater no Rails.
2. **Propriedade Estritamente Sticky**: Dado um mesmo `id` de experimento e um mesmo `visitor_id`, o hash SHA-256 será **eternamente idêntico**. O visitante pode atualizar a página 1.000 vezes em dispositivos ou dias diferentes (desde que mantenha o cookie), e cairá infalivelmente no mesmo `bucket`.
3. **Distribuição Uniforme**: Propriedades de avalancha de hashes criptográficos garantem que a amostragem convirja matematicamente para 50/50 sem viés de ordenação.

---

### 3.2 Pipeline de Ingestão Idempotente e Proteção Amostral

A integridade do denominador e numerador é garantida no modelo [`Experiment`](file:///home/dener/studies/live-coding-ror/growth_lab/app/models/experiment.rb#L24-L38):

```ruby
def record_exposure!(visitor_id, variant)
  events.find_or_create_by!(visitor_id: visitor_id, kind: "exposure") do |e|
    e.variant = variant
  end
rescue ActiveRecord::RecordNotUnique
  retry # Lida elegantemente com concorrência race-condition no banco
end

def record_conversion!(visitor_id, metric_kind = primary_metric.presence || "conversion")
  exposure = events.find_by(visitor_id: visitor_id, kind: "exposure")
  return nil unless exposure # Guardrail: Nunca registra conversão órfã!

  events.create!(visitor_id: visitor_id, variant: exposure.variant, kind: metric_kind)
end
```

#### Detalhes Arquiteturais de Resiliência:
* **Índice Único no Banco ([schema.rb](file:///home/dener/studies/live-coding-ror/growth_lab/db/schema.rb#L25))**: A migration define `add_index :events, [:experiment_id, :visitor_id, :kind], unique: true`. Se o visitante der clique duplo ou recarregar a página disparando requisições paralelas, o PostgreSQL rejeita a segunda inserção no nível do disco via erro de violação de unicidade, blindando o teste contra inflação artificial de acessos.
* **Validação Estrita de Funil**: `record_conversion!` exige a pré-existência do fato de `exposure`. Se um bot disparar um `POST` direto na rota de conversão contornando a landing page, o sistema descarta o evento em silêncio, protegendo a pureza da amostra.

---

### 3.3 Agregação SQL Multimétrica & Estatística Transcendental em Ruby

Para alimentar a Ilha reativa e os relatórios, o serviço [`ExperimentStats`](file:///home/dener/studies/live-coding-ror/growth_lab/app/services/experiment_stats.rb#L111-L129) executa o motor estatístico:

```ruby
def load_counts
  experiment.events
            .group(:variant, :kind)
            .count
            # Gera um mapa instantâneo: { "control" => { "exposure" => 409, "checkout_completed" => 95 } }
end
```

#### Vantagens de Escalabilidade:
1. **Prevenção de OOM (Out Of Memory)**: Em vez de fazer `experiment.events.where(kind: "conversion")`, o que instanciaria centenas de milhares de objetos ActiveRecord estourando a heap do Ruby, fazemos o próprio motor de agregação nativo do PostgreSQL computar as contagens.
2. **Independência Criptográfica e Científica**: A função normal depende da função erro (`erf`). Em vez de importar gems pesadas nativas em C ou delegar para microserviços Python, implementamos a aproximação polinomial de precisão de **Abramowitz & Stegun** diretamente em Ruby puro ([`normal_cdf`](file:///home/dener/studies/live-coding-ror/growth_lab/app/services/experiment_stats.rb#L121-L129)), rodando em microssegundos.

---

### 3.4 Reatividade Live via Hotwire / Turbo Streams

O ecossistema moderno do Rails 8 elimina a necessidade de construir SPAs pesadas em React/Redux apenas para ter atualizações em tempo real.

No modelo [`Event`](file:///home/dener/studies/live-coding-ror/growth_lab/app/models/event.rb#L10-L24), acoplamos o lifecycle de persistência ao ActionCable:

```ruby
after_create_commit :broadcast_stats

private

def broadcast_stats
  broadcast_replace_to(
    experiment,
    target: "experiment_stats",
    partial: "experiments/stats",
    locals: { experiment: experiment, stats: ExperimentStats.new(experiment) }
  )
end
```

#### Mecânica do Broadcast Assíncrono:
1. **Assinatura no Client**: Na view [`show.html.erb`](file:///home/dener/studies/live-coding-ror/growth_lab/app/views/experiments/show.html.erb), a tag `<%= turbo_stream_from @experiment %>` abre um canal WebSocket persistente.
2. **Targeting Cirúrgico**: O partial `_stats.html.erb` está encapsulado em `<div id="experiment_stats">`.
3. **Pipelining Live**: Assim que qualquer visitante converte, a thread do banco dispara o callback `after_create_commit`. O Rails renderiza a barra de progresso, calcula o p-valor atualizado e despacha apenas o fragmento HTML exato pela conexão aberta. O navegador do Growth Engineer injeta o novo DOM instantaneamente via Morphing.

---

## Conclusão

Dominar a interseção entre matemática estatística frequentista e engenharia de software de baixo atrito é o que transforma uma empresa movida a opiniões (*HiPPO - Highest Paid Person's Opinion*) em uma potência movida a experimentação contínua. 

A arquitetura do `growth_lab` serve como um blueprint definitivo no estado da arte do Ruby on Rails 8.
