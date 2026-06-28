# Growth Lab — Comprehensive Study & Interview Guide (Senior Product Engineer - Growth)

> **English Version** — Complete compilation of Model Interview Answers, Mock Interview Practice Guide, Theoretical Foundations of A/B Testing, Integrated Growth Engineering Concepts, and Technical Architecture.

---

## Table of Contents
1. [Model Interview Answers](#chapter-1--model-interview-answers)
2. [Mock Interview & Practice Guide](#chapter-2--mock-interview--practice-guide)
3. [Theoretical Foundations of A/B Testing & Experimentation](#chapter-3--theoretical-foundations-of-ab-testing)
4. [The Integrated Concept of Growth & A/B Testing](#chapter-4--the-integrated-concept-of-growth--ab-testing)
5. [Project Technical Architecture (README & CLAUDE)](#chapter-5--project-technical-architecture)

---

## Chapter 1 — Model Interview Answers

# ✅ Respostas-modelo — Senior Product Engineer (Growth) @ Hubstaff

Respostas nível sênior para as ~10 perguntas mais prováveis (ver `INTERVIEW_PREP.md`).
Cada uma: **EN** (o que falar na entrevista) + *PT* (a mesma ideia em português pra fixar).
Não decore — entenda a estrutura e fale com suas palavras.

---

## Q2 — Sticky deterministic assignment

**EN:** "I don't store assignments. I hash a stable key — the experiment id plus the visitor id — with SHA256, take the first bytes as an integer, and mod 100 to get a bucket from 0 to 99. Below 50 is control, the rest is treatment. Because the same visitor and experiment always produce the same hash, assignment is sticky with zero writes per request — no flicker, fully reproducible, and trivially testable. The visitor id itself comes from a cookie so it survives across requests. To change the split or add arms I just change the bucket thresholds; the determinism stays."

*PT:* "Eu não armazeno a atribuição. Faço um hash de uma chave estável — id do experimento + id do visitante — com SHA256, pego os primeiros bytes como inteiro e tiro mod 100 pra ter um bucket de 0 a 99. Abaixo de 50 é control, o resto é treatment. Como o mesmo visitante e experimento sempre geram o mesmo hash, a atribuição é sticky com zero escrita por request — sem flicker, reproduzível e fácil de testar. O id do visitante vem de um cookie, então persiste entre requests. Pra mudar o split ou adicionar braços, só mudo os limites do bucket; o determinismo se mantém."

---

## Q3 — Exposure vs conversion (denominator vs numerator)

**EN:** "An exposure means the visitor actually saw the variant — that's the denominator. A conversion is the goal action — the numerator. Conversion rate is conversions over exposures, per arm. The denominator has to be exposures, not 'all users', because someone who never entered the experiment shouldn't dilute the rate. Mixing those up is the most common way to compute a wrong, usually understated, conversion rate."

*PT:* "Uma exposure significa que o visitante de fato viu a variante — é o denominador. Uma conversão é a ação-alvo — o numerador. A taxa de conversão é conversões sobre exposures, por braço. O denominador tem que ser exposures, não 'todos os usuários', porque quem nunca entrou no experimento não pode diluir a taxa. Confundir isso é o erro mais comum pra calcular uma taxa errada, normalmente subestimada."

---

## Q5 — "+20% lift, can you ship?"

**EN:** "Not yet — a point estimate of lift tells me nothing without uncertainty. 12 vs 10 percent could easily be noise if the sample is small. I'd run a two-proportion z-test, get the p-value, and look at the 95% confidence interval on the difference. If the interval crosses zero or p is above 0.05, it's inconclusive and I don't ship — I either keep collecting until I hit the pre-computed sample size, or I stop and call it flat. I'd also check guardrail metrics and SRM before trusting the number at all. Ship is a decision about the interval and the guardrails, not about the headline lift."

*PT:* "Ainda não — uma estimativa pontual de lift não diz nada sem incerteza. 12 vs 10 por cento pode ser ruído fácil se a amostra for pequena. Eu rodaria um z-test de duas proporções, pegaria o p-valor e olharia o IC 95% da diferença. Se o intervalo cruza zero ou o p passa de 0.05, é inconclusivo e não subo — ou continuo coletando até bater o tamanho de amostra pré-calculado, ou paro e declaro flat. Também checaria guardrails e SRM antes de confiar no número. Subir é uma decisão sobre o intervalo e as guardrails, não sobre o lift de manchete."

---

## Q6 — Two-proportion z-test / p-value for a PM

**EN:** "Imagine the two variants are actually identical — no real difference. Even then, random chance will make their measured rates differ a bit. The z-test asks: how many standard errors apart are the two rates? The p-value turns that into a probability — the chance of seeing a gap this big or bigger purely by luck if the variants were truly identical. A small p, under 0.05, means 'this gap is hard to explain by luck alone', so we treat the difference as real. The key caveat: the p-value is NOT the probability that treatment is better — it's the probability of the data under the 'no difference' assumption."

*PT:* "Imagina que as duas variantes são na verdade idênticas — sem diferença real. Mesmo assim, o acaso faz as taxas medidas diferirem um pouco. O z-test pergunta: quantos erros-padrão separam as duas taxas? O p-valor transforma isso numa probabilidade — a chance de ver uma diferença desse tamanho ou maior só por sorte, se as variantes fossem realmente iguais. Um p pequeno, abaixo de 0.05, quer dizer 'essa diferença é difícil de explicar só por sorte', então tratamos como real. A ressalva chave: o p-valor NÃO é a probabilidade de a treatment ser melhor — é a probabilidade dos dados sob a hipótese de 'nenhuma diferença'."

---

## Q8 — How many more visitors do I need?

**EN:** "I'd do a sample-size calculation up front. It depends on three things: the baseline conversion rate, the minimum effect I care about detecting (the MDE — say a 2-point absolute lift), and the statistical power I want, typically 80%, plus the significance level, 5%. Plug those into the standard two-proportion sample-size formula and you get the visitors needed per arm. Then 'how many more' is just that target minus current exposures. The discipline here is fixing this number before the experiment starts — that's what protects you from peeking and stopping early on noise."

*PT:* "Eu faria um cálculo de tamanho de amostra antes. Depende de três coisas: a taxa base de conversão, o efeito mínimo que quero detectar (o MDE — digamos 2 pontos absolutos de lift), e o poder estatístico que quero, tipicamente 80%, mais o nível de significância, 5%. Joga isso na fórmula padrão de tamanho de amostra pra duas proporções e você tem os visitantes necessários por braço. Aí 'quantos faltam' é só esse alvo menos as exposures atuais. A disciplina aqui é fixar esse número antes de começar o experimento — é o que te protege de peeking e de parar cedo no ruído."

---

## Q9 — Peeking / multiple comparisons

**EN:** "Peeking is checking the experiment repeatedly and stopping the moment you see p below 0.05. The problem is that with enough looks, you'll eventually cross that line by chance even when there's no real effect — so your false-positive rate is way above the 5% you think you have. Same family of problem as testing many metrics at once. Fixes: commit to a fixed sample size and only judge at the end; or use methods built for continuous monitoring — sequential testing with alpha-spending, or a Bayesian approach where looking early isn't a sin. For multiple metrics, correct for it, e.g. Bonferroni, or designate one primary metric and treat the rest as exploratory."

*PT:* "Peeking é checar o experimento repetidamente e parar no instante que vê p abaixo de 0.05. O problema é que, com olhadas suficientes, você acaba cruzando essa linha por acaso mesmo sem efeito real — então sua taxa de falso-positivo fica bem acima dos 5% que você acha que tem. Mesma família de problema de testar muitas métricas de uma vez. Soluções: fixar um tamanho de amostra e só julgar no fim; ou usar métodos feitos pra monitoramento contínuo — teste sequencial com alpha-spending, ou abordagem bayesiana onde olhar cedo não é pecado. Pra múltiplas métricas, corrija, tipo Bonferroni, ou defina uma métrica primária e trate o resto como exploratório."

---

## Q10 — SRM (sample ratio mismatch)

**EN:** "SRM is when the observed split between arms is significantly off from what you designed — you intended 50/50 but you're seeing, say, 54/46 with large samples. You test it with a chi-square goodness-of-fit on the exposure counts. If it's significant, something is broken upstream: a bug in assignment, a redirect dropping one arm, bot traffic landing unevenly, or logging that misses exposures for one variant. The important part is that SRM invalidates the whole experiment — if the populations aren't comparable, the conversion comparison is meaningless. So SRM is a gate I check before I even look at the lift."

*PT:* "SRM é quando o split observado entre os braços foge significativamente do que você projetou — você queria 50/50 mas está vendo, digamos, 54/46 com amostras grandes. Você testa com um qui-quadrado de aderência nas contagens de exposure. Se der significativo, algo está quebrado upstream: bug na atribuição, um redirect derrubando um braço, tráfego de bot caindo desigual, ou logging que perde exposures de uma variante. O ponto importante é que SRM invalida o experimento inteiro — se as populações não são comparáveis, a comparação de conversão não significa nada. Então SRM é um portão que eu checo antes mesmo de olhar o lift."

---

## Q13 — Turbo Frame vs Turbo Stream

**EN:** "A Turbo Frame is a region of the page that navigates independently — a link or form inside it only replaces that frame, identified by a matching id. It's perfect for inline editing: click edit on a card and only that card swaps to a form, rest of the list untouched. A Turbo Stream is a set of explicit mutation instructions — replace, append, prepend, remove — targeting one or more elements by id. It can come back as a response to a form, or be pushed over a WebSocket. Rule of thumb: Frame for 'navigate this box', Stream for 'surgically update these elements', especially when the update isn't tied to a user navigation — like a real-time broadcast."

*PT:* "Um Turbo Frame é uma região da página que navega de forma independente — um link ou form dentro dele só substitui aquele frame, identificado por um id que casa. É perfeito pra edição inline: clica editar num card e só aquele card vira form, o resto da lista intacto. Um Turbo Stream é um conjunto de instruções explícitas de mutação — replace, append, prepend, remove — mirando um ou mais elementos por id. Pode voltar como resposta de um form, ou ser empurrado por um WebSocket. Regra: Frame pra 'navegar essa caixa', Stream pra 'atualizar cirurgicamente esses elementos', principalmente quando o update não está ligado a uma navegação do usuário — tipo um broadcast em tempo real."

---

## Q14 — Real-time stats with no polling, no custom JS

**EN:** "On the view I subscribe to the experiment's channel with turbo_stream_from. On the model, after an event is committed, I recompute the stats and call broadcast_replace_to targeting the stats panel's dom id, rendering the same partial the page used. So when any new exposure or conversion lands — including simulated traffic — every connected dashboard gets the fresh panel pushed over the WebSocket and Turbo swaps it in place. No polling, no fetch, no hand-written JS — Action Cable, backed by Solid Cable on Postgres, carries it. The trade-off to flag is that broadcasting recomputed HTML per event doesn't scale to very high event rates; at scale I'd debounce, batch, or push deltas instead of re-rendering."

*PT:* "Na view eu assino o canal do experimento com turbo_stream_from. No model, depois que um evento é commitado, recalculo as stats e chamo broadcast_replace_to mirando o dom id do painel de stats, renderizando o mesmo partial que a página usou. Então quando qualquer exposure ou conversão nova chega — incluindo tráfego simulado — todo dashboard conectado recebe o painel atualizado empurrado pelo WebSocket e o Turbo troca no lugar. Sem polling, sem fetch, sem JS escrito à mão — Action Cable, com Solid Cable no Postgres por baixo, carrega isso. O trade-off pra sinalizar é que transmitir HTML recalculado por evento não escala pra taxas muito altas; em escala eu faria debounce, batch, ou empurraria deltas em vez de re-renderizar."

---

## Q16 — Why mount the Vue island on `turbo:load`

**EN:** "Because with Turbo Drive the page never does a real full reload — Turbo intercepts navigation and swaps the body, so DOMContentLoaded fires only on the very first hit and never again. If I mounted on that, the chart would silently fail to appear after any in-app navigation. turbo:load fires on the initial load AND on every Turbo navigation, so the island mounts reliably every time. I also guard with a data-mounted flag so a re-fire doesn't mount Vue twice on the same node. The initial stats are passed in through a data attribute as JSON; live updates after that come from the Turbo Stream broadcast, not from Vue itself."

*PT:* "Porque com Turbo Drive a página nunca faz um reload completo de verdade — o Turbo intercepta a navegação e troca o body, então o DOMContentLoaded dispara só no primeiríssimo acesso e nunca mais. Se eu montasse nele, o gráfico silenciosamente não apareceria depois de qualquer navegação interna. O turbo:load dispara no load inicial E em toda navegação Turbo, então a ilha monta de forma confiável sempre. Também protejo com uma flag data-mounted pra um re-disparo não montar o Vue duas vezes no mesmo nó. As stats iniciais vão por um data attribute como JSON; updates ao vivo depois disso vêm do broadcast Turbo Stream, não do próprio Vue."

---

## Frases de fechamento que mostram senioridade

- **EN:** "Shipping is a decision under uncertainty — my job is to make that uncertainty explicit, not to hide it behind a single number."
  *PT:* "Subir é uma decisão sob incerteza — meu trabalho é tornar essa incerteza explícita, não escondê-la atrás de um único número."
- **EN:** "Before I trust any lift, I check the experiment is even valid — SRM, instrumentation, and guardrails first."
  *PT:* "Antes de confiar em qualquer lift, eu checo se o experimento é válido — SRM, instrumentação e guardrails primeiro."
- **EN:** "Server-rendered HTML by default; a JS island only where rich interactivity earns its complexity."
  *PT:* "HTML renderizado no servidor por padrão; uma ilha JS só onde a interatividade rica justifica a complexidade."


---

## Chapter 2 — Mock Interview & Practice Guide

# 🎤 Mock Interview — Senior Product Engineer (Growth Team) @ Hubstaff

Simulação de entrevista técnica de **45 min** cobrindo os assuntos que o Growth Lab pratica.
Para cada pergunta: **EN** / *PT* / nota do que estão avaliando.

Estrutura: aquecimento → estatística de A/B → design técnico (Hotwire/front) → produto/tradeoffs → suas perguntas.

---

## Bloco 0 — Aquecimento (≈5 min)

**1.** **EN:** "Walk me through an experiment you'd run end-to-end. How do you go from a hypothesis to a ship/no-ship decision?"
*PT:* "Me conta um experimento de ponta a ponta. Como você vai de uma hipótese até a decisão de subir ou não subir?"
→ Avaliam se você tem um *modelo mental completo*: hipótese → métrica primária → assignment → exposure/conversão → significância → veredito.

---

## Bloco 1 — A/B testing & estatística (≈15 min, o coração da vaga)

**2.** **EN:** "How do you assign a visitor to a variant so that they always see the same one, without writing to the database on every request?"
*PT:* "Como você atribui um visitante a uma variante de forma que ele sempre veja a mesma, sem gravar no banco a cada request?"
→ Resposta forte: **hash determinístico** de `(experiment_id + visitor_id)` → bucket 0–99 → 50/50. Sticky, reproduzível, zero escrita por request, sem flicker. (É exatamente `Experiment#variant_for`.)

**3.** **EN:** "What's the difference between an exposure and a conversion, and why does it matter which is the denominator?"
*PT:* "Qual a diferença entre exposure e conversão, e por que importa qual é o denominador?"
→ Exposure = denominador (quem *viu*), conversão = numerador. Taxa = conv/exposure. Erro comum: usar total de usuários no denominador → dilui a taxa e enviesa.

**4.** **EN:** "Why should a conversion only count for someone who was already exposed?"
*PT:* "Por que uma conversão só deve contar para quem já foi exposto?"
→ Sem isso o numerador e denominador medem populações diferentes → taxa inválida. (No app: `record_conversion!` retorna `nil` se não há exposure.)

**5.** **EN:** "You see treatment at 12% vs control at 10% — a +20% lift. Can you ship? Walk me through how you'd decide."
*PT:* "Treatment com 12% e control com 10% — lift de +20%. Pode subir? Me mostre como você decidiria."
→ **Lift alto ≠ significativo.** Precisa olhar p-valor (z-test de 2 proporções) e o IC 95% da diferença. Se o IC cruza zero / p ≥ 0.05 → inconclusivo, *não* sobe.

**6.** **EN:** "Explain a two-proportion z-test like I'm a PM. What's the p-value actually telling me?"
*PT:* "Explica um z-test de duas proporções como se eu fosse um PM. O que o p-valor realmente me diz?"
→ Probabilidade de ver uma diferença *desse tamanho ou maior* se na verdade não houvesse diferença (H0 verdadeira). p < 0.05 = improvável ser só ruído. Cuidado: **não** é "probabilidade de a hipótese ser verdadeira".

**7.** **EN:** "What's a confidence interval here, and why is it often more useful than a single p-value?"
*PT:* "O que é o intervalo de confiança aqui, e por que ele costuma ser mais útil que só o p-valor?"
→ Faixa plausível para a diferença real de proporções. Mostra *magnitude e incerteza* (se cruza 0 = inconclusivo), não só sim/não.

**8.** **EN:** "Your experiment isn't significant yet. How would you know how many more visitors you need?"
*PT:* "Seu experimento ainda não é significativo. Como você saberia quantos visitantes faltam?"
→ **Cálculo de tamanho de amostra** a partir de base rate, MDE (efeito mínimo detectável) e power (ex.: 80%). É o exercício 2 do README — vale ter a fórmula na ponta da língua.

**9.** **EN:** "What is peeking / the multiple-comparisons problem, and how do you avoid fooling yourself?"
*PT:* "O que é 'peeking' / problema de comparações múltiplas, e como evitar se enganar?"
→ Olhar resultados repetidamente e parar no primeiro p < 0.05 infla o falso-positivo. Soluções: fixar tamanho de amostra antes, correções sequenciais, ou abordagem bayesiana.

**10.** **EN:** "What is SRM (sample ratio mismatch) and why does it invalidate an experiment?"
*PT:* "O que é SRM (sample ratio mismatch) e por que ele invalida um experimento?"
→ Split observado foge muito do esperado (ex.: 60/40 em vez de 50/50) → sinal de bug no assignment/logging; os resultados não são confiáveis. (Exercício 5 do README.)

**11.** **EN:** "What's a guardrail metric? Give an example for Hubstaff."
*PT:* "O que é uma guardrail metric? Dá um exemplo pra Hubstaff."
→ Métrica de proteção que bloqueia o ship mesmo com a primária positiva (ex.: bounce, churn, latência, tempo de setup). Vencer na primária mas piorar a guardrail = não sobe.

**12.** **EN (curveball):** "When would you prefer a Bayesian approach ('P(treatment > control)') over a frequentist p-value?"
*PT:* "Quando você preferiria uma abordagem bayesiana ('P(treatment > control)') ao p-valor frequentista?"
→ Decisões com peeking contínuo, amostras menores, comunicação mais intuitiva pro time de produto. (Exercício 3.)

---

## Bloco 2 — Design técnico: Rails + Hotwire + front (≈15 min)

**13.** **EN:** "Difference between a Turbo Frame and a Turbo Stream? When do you reach for each?"
*PT:* "Diferença entre Turbo Frame e Turbo Stream? Quando usar cada um?"
→ Frame = troca *um pedaço* da página numa navegação/form (ex.: edição inline do card). Stream = envia *fragmentos de update* (replace/append/etc.), inclusive via WebSocket, podendo atualizar *múltiplos* alvos sem navegação.

**14.** **EN:** "How would you make a stats panel update in real time across all open dashboards, with no polling and no custom JS?"
*PT:* "Como você faria um painel de stats atualizar em tempo real em todos os dashboards abertos, sem polling e sem JS custom?"
→ `turbo_stream_from` na view + `after_create_commit` no model fazendo `broadcast_replace_to`. Action Cable/Solid Cable por baixo. (Exatamente `Event#broadcast_stats`.)

**15.** **EN:** "Why broadcast from `after_create_commit` instead of `after_create`?"
*PT:* "Por que fazer o broadcast no `after_create_commit` e não no `after_create`?"
→ `_commit` garante que a transação já foi persistida antes de empurrar o update — senão você pode transmitir um estado que ainda pode dar rollback, ou recalcular stats sem o registro novo visível.

**16.** **EN:** "There's a Vue component embedded in a Rails page. Why mount it on `turbo:load` instead of `DOMContentLoaded`?"
*PT:* "Tem um componente Vue embutido numa página Rails. Por que montar no `turbo:load` em vez de `DOMContentLoaded`?"
→ Com Turbo Drive a página *não recarrega de verdade*; `DOMContentLoaded` só dispara uma vez. `turbo:load` dispara a cada navegação Turbo. Bônus: o guard `dataset.mounted` evita montar duas vezes.

**17.** **EN:** "How does data get from Rails into that Vue island? Trade-offs of that approach?"
*PT:* "Como os dados chegam do Rails até essa ilha Vue? Trade-offs dessa abordagem?"
→ Via `data-stats` (JSON serializado no `data-attribute`). Simples e sem fetch extra; trade-off: dado inicial é snapshot, e payload grande no HTML. Updates ao vivo aqui vêm do Turbo Stream, não do Vue.

**18.** **EN:** "When would you use Stimulus vs a full Vue/React component?"
*PT:* "Quando usar Stimulus vs um componente Vue/React completo?"
→ Stimulus = comportamento leve sobre HTML do servidor (ex.: copiar link — values/targets/actions). Vue/React = UI com estado/render próprio complexo (ex.: gráfico). Regra: HTML do servidor por padrão, ilha só onde precisa de interatividade rica.

**19.** **EN:** "The simulator inserts 200 events one by one. What's the performance concern and how do you compute stats efficiently?"
*PT:* "O simulador insere 200 eventos um a um. Qual a preocupação de performance e como você calcula as stats de forma eficiente?"
→ N+1 / carregar milhares de rows na memória. Solução: **uma query agregada** `group(:variant, :kind).count` (é o `load_counts`). Em escala: inserts em lote, contadores materializados, jobs assíncronos.

**20.** **EN:** "How do you guarantee a visitor isn't logged as exposed twice?"
*PT:* "Como você garante que um visitante não seja registrado como exposto duas vezes?"
→ **Índice único** em `(experiment_id, visitor_id, kind)` + `find_or_create_by!` com retry em `RecordNotUnique`. Idempotência garantida no banco, não só no código.

---

## Bloco 3 — Produto, escala e tradeoffs (≈8 min)

**21.** **EN:** "What's a kill switch and why does every experiment need one?"
*PT:* "O que é um kill switch e por que todo experimento precisa de um?"
→ Desligar a variante na hora se ela quebrar uma métrica/UX, sem deploy. (No app: `status` running→stopped.) Segurança operacional > esperar análise.

**22.** **EN:** "This app computes stats with raw SQL counts on every request. How would this break at Hubstaff scale, and what would you change?"
*PT:* "Esse app calcula stats com counts no banco a cada request. Como isso quebra na escala da Hubstaff, e o que você mudaria?"
→ Eventos em milhões → counts caros. Soluções: contadores pré-agregados/rollups, cache (Solid Cache), pipeline de eventos, materialized views, amostragem.

**23.** **EN:** "How would you generalize 50/50 assignment to a 3-arm test with arbitrary splits (e.g. 70/20/10)?"
*PT:* "Como você generalizaria o assignment 50/50 pra um teste de 3 braços com splits arbitrários (ex.: 70/20/10)?"
→ Mesmo hash → bucket 0–99 → faixas cumulativas (0–69, 70–89, 90–99). Mantém determinismo/sticky. (Exercício 1.)

**24.** **EN:** "How do you decide what the primary metric should be for a given feature? What makes a bad primary metric?"
*PT:* "Como você decide qual deve ser a métrica primária de uma feature? O que faz uma métrica primária ruim?"
→ Boa: ligada ao objetivo do negócio, sensível, mensurável cedo. Ruim: vanity metric, muito downstream/ruidosa, fácil de gamear.

**25.** **EN (judgment):** "Results are flat (no significant difference) after a full run. What do you do?"
*PT:* "Depois de uma rodada completa, o resultado deu flat (sem diferença significativa). O que você faz?"
→ Não é "fracasso": verifique poder/SRM/instrumentação, segmente (heterogeneidade), reavalie a hipótese. Decida pelo custo de manter vs reverter.

---

## Bloco 4 — Suas perguntas pro entrevistador (≈2 min)

**26.** **EN:** "How does the Growth team currently decide when an experiment is conclusive — fixed horizon, sequential, or Bayesian?"
*PT:* "Como o time de Growth decide hoje quando um experimento é conclusivo — horizonte fixo, sequencial ou bayesiano?"

**27.** **EN:** "What does your experimentation platform/tooling look like, and what's the biggest pain point in it today?"
*PT:* "Como é a plataforma/ferramentaria de experimentação de vocês, e qual a maior dor dela hoje?"
→ Mostra senioridade: você pensa em *infra de experimentação*, não só em rodar um teste.

---

## Como treinar com isso

- **Quase certas** (são exatamente o que o app demonstra + o mapa do README): **2, 3, 5, 6, 13, 14, 16**.
- **Curveballs sênior** (exercícios não resolvidos do README — separam pleno de sênior): **8, 9, 10, 11, 12** (sample size, peeking, SRM, guardrail, bayesiano).

> Mapa conceito→arquivo está no `README.md`. A teoria mais profunda está no `../HUBSTAFF_STUDY_GUIDE.md`.


---

## Chapter 3 — Theoretical Foundations of A/B Testing

### Preface: Motivation and Core Principles
This section translates the theoretical foundations behind the A/B testing concepts implemented in Growth Lab, essential for Senior Product Engineer (Growth) interviews. The focus is mastering the **"why"** behind experimentation methodology, not merely the procedural **"how"**.

#### 1. Deterministic Hashing vs. Stored Assignment
- **Concept**: Variant assignment is computed dynamically via `Digest::SHA256.hexdigest("#{id}:#{visitor_id}") % 100` rather than stored in a database table.
- **Why it matters**: Guarantees zero DB writes per request, zero UI flicker, high performance, and perfect stickiness across sessions.

#### 2. Exposure vs. Conversion (Denominator Integrity)
- **Concept**: An exposure represents a visitor actually rendering the variant screen (the denominator). A conversion is the target action (the numerator).
- **Why it matters**: Computing rates over "all assigned visitors" rather than "exposed visitors" dilutes the metric and introduces severe bias. `Event` rows enforce this via unique indexes and strict existence validation.

#### 3. Statistical Significance & Two-Proportion z-test
- **Concept**: Evaluates whether the observed gap between treatment and control is explainable by random chance under the Null Hypothesis (H₀).
- **Key Metrics**: Conversion Rate, Relative Lift, Two-tailed p-value (p < 0.05), and 95% Confidence Intervals. If the 95% CI crosses zero, the result is inconclusive regardless of headline lift.

#### 4. Pre-computing Sample Size & Statistical Power
- **Concept**: Determining required sample size *before* launching an experiment based on baseline conversion, Minimum Detectable Effect (MDE), significance level (α = 0.05), and power (1 - β = 0.80).

#### 5. Senior vs. Junior Pitfalls in Experimentation
1. **Peeking / Early Stopping**: Inspecting p-values repeatedly and stopping when p < 0.05 inflates false positive rates.
2. **Underpowered Experiments**: Making shipping decisions on small sample sizes.
3. **Multiple Comparisons**: Testing numerous metrics without Bonferroni corrections.
4. **Ignoring Guardrails**: Shipping conversion gains that degrade system latency or increase user churn.
5. **Sample Ratio Mismatch (SRM)**: Observing 53/47 traffic splits when 50/50 was expected indicates assignment flaws and invalidates the test.

---

## Chapter 4 — The Integrated Concept of Growth & A/B Testing

### 1. GROWTH: Mindset Moving Business Metrics
Growth engineering starts with a testable business hypothesis across the user journey (Acquisition, Activation, Retention, Revenue, Referral). Features shipped without causal measurement are mere engineering output. Real growth requires a direct link between technical execution and funnel velocity.

### 2. TESTING: Scientific Experimentation
Controlled experimentation isolates variables to establish true causal validity. We actively seek evidence that might falsify our hypothesis (e.g., monitoring Day 1 dropouts when introducing guided onboarding).

### 3. CONTROLLED A/B: Real-time Feedback Loops
By leveraging Rails 8, Hotwire (Turbo Streams & Frames), PostgreSQL aggregate queries, and WebSocket broadcasting (`SolidCable`), Growth Lab demonstrates how autonomous growth teams can ship, monitor, and evaluate experiments rapidly with minimal operational overhead.

---

## Chapter 5 — Project Technical Architecture

### Project Overview (English Summary)
Growth Lab is a Rails 8 full-stack study application built to practice A/B testing engineering concepts.
- **Stack**: Rails 8.1, PostgreSQL 15 (Docker port 5433), Hotwire (Turbo + Stimulus), Vue.js island (via importmap), Tailwind CSS.
- **Key Files**:
  - `app/models/experiment.rb`: Deterministic assignment logic (`#variant_for`).
  - `app/models/event.rb`: Source of truth for exposures and conversions.
  - `app/services/experiment_stats.rb`: Pure Ruby statistical calculation engine (z-score, p-value, 95% CI).
  - `app/javascript/components/results_chart.js`: Reactive Vue island mounted on Turbo Drive navigation events.
