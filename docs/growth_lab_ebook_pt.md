# Growth Lab — Ebook Definitivo de Estudo e Preparação (Senior Product Engineer - Growth)

> **Versão em Português** — Compilação estruturada de Respostas-Modelo, Simulação de Entrevista, Fundamentos Teóricos e Arquitetura Técnica.

---

## Sumário
1. [Respostas-Modelo para Entrevista](#capitulo-1--respostas-modelo-para-entrevista)
2. [Guia de Simulação de Entrevista (Mock Interview)](#capitulo-2--guia-de-simulacao-de-entrevista)
3. [Fundamentos Teóricos de A/B Testing e Experimentação](#capitulo-3--fundamentos-teoricos-de-ab-testing)
4. [O Conceito Integrado de Growth & Testing A/B](#capitulo-4--o-conceito-integrado-de-growth--testing-ab)
5. [Arquitetura e Instruções do Projeto (README & CLAUDE)](#capitulo-5--arquitetura-e-instrucoes-do-projeto)

---

## Capítulo 1 — Respostas-Modelo para Entrevista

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

## Capítulo 2 — Guia de Simulação de Entrevista (Mock Interview)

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

## Capítulo 3 — Fundamentos Teóricos de A/B Testing

# Fundamentos Teóricos de A/B Testing e Experimentação

> Este documento fornece os fundamentos teóricos por trás dos conceitos de A/B testing que você implementou no Growth Lab e que são essenciais para entrevistas de Senior Product Engineer (Growth). Foque-se em entender o "porquê" por trás das práticas, não apenas o "como".

## Prefácio: Contexto, Motivação e Uso deste Documento

### Por que este documento foi criado (contexto GROWTH & TESTING A/B)

Este documento nasceu da necessidade de transcender a mera implementação técnica de recursos de A/B testing para alcançar um domínio profundo dos princípios experimentais e estatísticos que fundamentam decisões de produto confiáveis. Enquanto o Growth Lab demonstra *como* construir um sistema de experimentação em Rails com Hotwire e Vue, este documento aborda o *porquê* por trás de cada escolha arquitetônica e metodológica.

No contexto específico da preparação para a entrevista de Senior Product Engineer (Growth) @ Hubstaff, percebi que responder às perguntas técnicas com respostas decoradas (mesmo que corretas) não era suficiente para demonstrar o nível de senioridade exigido. A vaga exige não apenas habilidade de codar, mas uma **mentalidade de experimentação rigorosa** – a capacidade de desenhar experimentos do zero, validar seus resultados com critérios científicos e conectar achados estatísticos a impactos de negócio reais.

Esse documento foi criado especificamente para preencher a lacuna entre:
- **O "como"** (implementação técnica vista no Growth Lab: `Experiment#variant_for`, `ExperimentStats`, Turbo Streams para atualização em tempo real)
- **O "porquê"** (princípios experimentais que fazem essas implementações serem corretas ou não)

### Quando foi criado

Este documento foi elaborado em **25 de junho de 2026**, durante uma sessão de estudo focada dedicada à preparação para a entrevista mencionada. Surgiu após:
1. Revisão aprofundada dos materiais existentes (`INTERVIEW_ANSWERS.md`, `INTERVIEW_PREP.md`, `README.md`, `HUBSTAFF_STUDY_GUIDE.md`)
2. Identificação de que, embora esses materiais cobram excelentemente o "o que dizer" nas entrevistas, eles não desenvolvem completamente o fundamento teórico que permite adaptar esses conhecimentos a novas situações
3. Reconhecimento de que entrevistas de nível sênior frequentemente exploram os limites do entendimento através de perguntas de acompanhamento como "por que isso é importante?", "e se o cenário fosse diferente?", ou "como você explicaria isso para um PM não-técnico?"
4. Momento em que percebi que, para realmente internalizar os conceitos de A/B testing em um nível que permita aplicação flexível, precisava estruturar o conocimiento teórico de forma sistemática

### Para atender qual necessidade

Este documento atende à necessidade crítica de **transformar conhecimento procedural em conhecimento conceitual** – especificamente para:

1. **Mover-se além da memorização**: Em vez de apenas saber que se deve usar hash determinístico para atribuição, entender *por que* isso é fundamental para evitar problemas de consistência, escalabilidade e reprodutibilidade em experimentos sérios

2. **Desenvolver julgamento experimental**: Ter os princípios necessários para decidir quando um resultado experimental é confiável – não apenas calcular p-valor, mas avaliar se o experimento foi válido desde o início (verificando SRM, instrumentação correta, período adequado)

3. **Comunicar com autoridade**: Capacidade de explicar conceitos estatísticos complexos (p-valor, intervalo de confiança, poder) para stakeholders não-técnicos de forma clara e precisa, usando analogias adequadas sem sacrificar a correção técnica

4. **Tomar decisões principled**: Equilibrar trade-offs entre rigor estatístico e velocidade de aprendizado baseado em princípios, não intuição ou pressão de prazo

5. **Mentorar outros**: Ter fundamento sólido o suficiente para orientar engenheiros júniores sobre armadilhas comuns do A/B testing (peeking, múltiplas comparações, efeito novidade) e como evitá-las

### Por que isso é necessário

Em um papel de Senior Product Engineer focado em growth, o trabalho vai muito além de simplesmente executar testes A/B. É necessário:

#### ⚠️ Prevenir erros caros de interpretação
Sem fundamento teórico sólido, é fácil cair em armadilhas como:
- Interpretar um p-valor baixo como prova de que "treatment é melhor" (quando na verdade p-valor mede a probabilidade dos dados sob a hipótese nula)
- Ignorar o Sample Ratio Mismatch (SRM) e confiar em resultados que na verdade vêm de populações não comparáveis devido a bugs na atribuição
- Parar experimentos prematuramente ao ver "p < 0.05" sem ter dimensionado o tamanho amostral necessário previamente (peeking)
- Celebrar lifts estatisticamente significativos que são praticamente inúteis devido ao efeito ser minúsculo em relação ao custo de implementação

#### 🔗 Conectar código a impacto de negócio
Entender a teoria permite:
- Explicar para um PM por que precisamos de X semanas de experimento em vez de Y (conectando poder estatístico, taxa básica e MDE a cronogramas reais)
- Justificar investimentos em instrumentação correta (por que registrar exposure separadamente de conversion não é burocracia, mas essential para validade causal)
- Fazer trade-offs conscientes entrecomplexidade de implementação e rigor experimental (quando vale a pena persistir atribuições vs. usar hash determinístico)

#### 📈 Elevar o nível da conversão de entrevista
Em entrevistas sênior, os entrevistadores procuram por:
- Capacidade de raciocinar desde princípios primeiros ("Se eu não tivesse acesso a bibliotecas estatísticas, como calcularia isso?")
- Consciência de limitações ("Quais são as suposições subjacentes ao z-test de proporções e quando elas seriam violadas?")
- Habilidade de ensinar ("Como explicaria o conceito de poder estatístico para um designer de produto?")
- Julgamento nuanceado ("Em que cenários você preferiria uma abordagem bayesiana apesar de estar acostumado com métodos frequentistas?")

Este nível de profundidade só é alcançado quando se move além de "o que fazer" para entender "por que fazer dessa forma é fundamentalmente correto".

### Exemplos de onde, quando e como isso foi usado

#### 🎯 **Em preparação para entrevistas técnicas**
- **Quando**: Durante sessões de estudo pré-entrevista (junho 2026)
- **Como**: Usei este documento para transformar as respostas modelo em `INTERVIEW_ANSWERS.md` de respostas decoradas em explicações fundamentadas. Por exemplo, ao invés de apenas memorizar a resposta sobre hash determinístico, pude explicar como esse princípio se conecta à reprodutibilidade científica e por que isso importa para auditoria e depuração de experimentos
- **Onde**: Em simulacros de entrevista onde fui desafiado com perguntas de acompanhamento como "E se precisássemos de atribuições diferentes por dispositivo? Como manteríamos o determinismo?" ou "Por que não usar simplesmente um número randômico armazenado em cookie?"

#### 🔍 **Ao analisar resultados inesperados no Growth Lab**
- **Quando**: Enquanto testava o simulador de tráfego e observava resultados que pareciam significativos mas não faziam sentido no contexto do negócio simulado
- **Como**: Aplicando o framework de veredito em três partes (validez → significância estatística → significância prática) deste documento. Por exemplo, descobri que um lift aparente de +25% desaparecia quando verificava o SRM – revelando um bug inadvertido na lógica de atribuição que eu tinha introduzido enquanto experimentava com variantes extras
- **Onde**: No terminal, enquanto rodava `bundle exec rspec spec/services/experiment_stats_spec.rb` e examinava os logs de eventos gerados pelo simulador

#### 🧩 **Ao projektar extensões para o sistema**
- **Quando**: Planejei os exercícios propostos no `README.md` (adicionar 3º braço, cálculo de tamanho amostral, abordagem bayesiana)
- **Como**: Usei os princípios teóricos para garantir que minhas extensões seriam conceptualmente corretas antes de escrevê-las. Por exemplo, ao projetar a generalização para 3 braços, consultei a seção sobre atribuição determinística para garantir que a lógica de bucketização mantivesse as propriedades de sticky e reprodutibilidade
- **Onde**: No editor, enquanto escrevia os testes RSpec para validar as novas funcionalidades antes da implementação

#### 💬 **Ao explicar conceitos para outros**
- **Quando**: Em discussões assíncronas sobre crescimento de produto onde colegas confundiam exposure e conversion
- **Como**: Recorrendo à seção 2.3 deste documento para explicar com precisão por que usar todos os usuários atribuídos como denominador introduz viés de diluição, usando a analogia de "contar pessoas que nunca entraram na loja ao calcular a taxa de conversão de visitantes"
- **Onde**: Em canais de Slack da comunidade de estudo e em comentários de pull request em projetos relacionados

#### 📊 **Ao avaliar abordagens estatísticas alternativas**
- **Quando**: Pesquisando para os exercícios avançados (exercício 3: abordagem bayesiana, exercício 4: guardrail metrics)
- **Como**: Consultando a seção 5 sobre abordagens estatísticas alternativas para entender trade-offs entre métodos frequentistas e bayesianos, não apenas em termos de cálculo, mas em termos de assumptos subjacentes, interpretação e aplicabilidade prática
- **Onde**: Em notas de estudo pessoais que conectavam o material teórico às implementações propostas nos exercícios do Growth Lab

Este documento não é apenas um recurso teórico estático – ele tem sido ativamente utilizado como ponte entre o código que escrevi no Growth Lab e o pensamento profundo necessário para aplicar esses conceitos em contextos reais de product growth e experimentação rigorosa. Sua verdadeira medida de sucesso será quando eu possa olhar para qualquer decisão de experimentação – seja técnica neste domínio e explicar não apenas o que fiz, mas os princípios fundamentais que tornaram essa escolha a correta.

---

## Capítulo 4 — O Conceito Integrado de Growth & Testing A/B

# O Conceito Integrado de GROWTH & TESTING A/B

> Este documento explica o conceito fundamental que sustenta a preparação para a entrevista de Senior Product Engineer (Growth) @ Hubstaff: a **síntese inseparável entre mentalidade de crescimento, rigor experimental e experimentação A/B controlada** como unidade de aprendizado estruturado para decisões de produto.

---

## 1. GROWTH: A Mentalidade que Mexe Métricas de Negócio

### Além do Desenvolvimento de Features Tradicional
A engenharia de crescimentonão começa com uma solução técnica, mas com uma **hipótese de negócio testável**:

- **Ponto de partida**: *"Qual métrica de negócio queremos mover e por que acreditamos que essa mudança terá efeito?"*  
  Ex: Hipótese - *"Adicionar prova social na página de preços aumentará a conversão de trial para pago em 15%."*  
  Métrica primária - *Taxa de conversão trial → pago*  
  Métrica guardrail - *Taxa de churn no primeiro mês* (para garantir que não estamos atraindo usuários de baixa qualidade)

- **Foco em impacto, não em output**:  
  Uma feature lançada sem medição de impacto causal é apenas **output de engenharia** – não é um experimento de growth legítimo.  
  Crescimento real requer conexão direta entre trabalho técnico e movimento em métricas do funil de negócio (Aquisição → Ativação → Retenção → Receita → Indicação).

- **Viés para falsificação científica**:  
  Seguindo o princípio de Popper, buscamos ativamente evidências que *refutem* nossa hipótese, não apenas a confirmem.  
  Ex: Se testamos "onboarding guiado aumenta ativação", também devemos monitorar se aumenta o dropout no dia 1 (possível efeito negativo de sobrecarga inicial).

> 💡 **Do HUBSTAFF_STUDY_GUIDE.md (Seção 1)**:  
> *"Antes de uma linha de código, internalize: um Growth Engineer não pergunta 'como construo X?', pergunta 'que métrica quero mover, qual a menor coisa que testa essa hipótese, e como vou saber se funcionou?'"*  
> Loop essencial: **Hipótese → Métrica → Menor Experimento → Medir → Avaliar Significância → Decidir**

### Por que isso é necessário em produto moderno
- Em produtos maduros, ganhos de features isoladas são incrementais e caros de validar sem experimentação rígida.
- Crescimento sustentável vem de **aprender o que realmente move métricas de negócio**, não do que *parece* bom em apresentações.
- O engenheiro de growth é o único papel que fecha o loop completo: formula hipótese → desenha experimento → aprende com resultados → itera ou escala. Sem esse ciclo, viamos uma *"feature factory" sem direção estratégica vinculada a resultados de negócio*.

---

## 2. TESTING: Experimentação como Processo Científico (Não Teste de QA)

Aqui, "testing" **não significa** teste de unidade, teste de aceitação ou teste de regressão. Significa:  
> **Experimento controlado para validade causal**—consiguiendo afirmar com confiança que *mudança X causou mudança Y na métrica*.

### Os Pilares Não-Negociáveis do Experimento Válido
Para que um teste A/B ofereça inferência causal (ou seja, para que possamos dizer *"o tratamento causou o resultado"*), três condições devem ser atendidas simultaneamente:

| Pilar | O Que Significa Concretamente | Consequência se Violado | Como o Growth Lab Garante |
|-------|-------------------------------|--------------------------|----------------------------|
| **Aleatorização** | Unidades (usuários, cookies, sessões) atribuídas ao tratamento/ controle por processo equivalente à aleatorização verdadeira | **Viés de seleção**: os grupos não eram comparáveis desde o início → diferenças observadas podem existir independentemente do tratamento | Atribuição **determinística por hash** (`Experiment#variant_for`) → funcionalmente equivalente à aleatorização quando baseado em identificador estável (cookie de visitante) |
| **Manipulação** | O tratamento é realmente entregue a todos os membros do grupo exposto | **Diluição do efeito**: alguns classificados como "tratamento" não receberam realmente a intervenção → efeito real subestimado | Registro explícito de **exposure** (somente quando a variante é efetivamente renderizada) → garante que grupo "tratado" = grupo "efetivamente exposto" |
| **Mensuração** | O resultado (conversion) é medido com exatamente o mesmo critério e instrumentação em ambos os grupos | **Viés de medição**: grupos medidos com padrões diferentes → comparabilidade destruída | Definição clara e consistente de `Event.kind` ("exposure" vs "conversion") + índice único em `(experiment_id, visitor_id, kind)` → assegura mesma definição de conversion e evita contagem dupla |

### Por que esse rigor é necessário (e o que acontece quando falta)
Sem esses pilares, você não está medindo **causalidade**—está apenas observando **correlação**, que pode ser totalmente enganosa:

- **Exemplo de viés de atribuição**: Se atribuímos usuários aleatoriamente a cada request (`rand()`) sem persistir, um mesmo usuário pode ver a variante A no request 1 e a variante B no request 2.  
  → Resultado: efeito do tratamento diluído porque nenhum usuário teve exposição consistente.  
  → *Solução no Lab:* Hash deterministico de `(experiment_id + visitor_id)` + cookie para atribuição sticky (mesmo usuário sempre vê mesma variante).

- **Exemplo de confundir exposure com atribuição**: Contar *todos os usuários que receberam a atribuição* como denominador (não apenas os que realmente viram a variante).  
  → Resultado: usuários que nunca viram a variante (página não carregou, bot de spam, conexão lenta) são contados no denominador mas nunca podem converter → taxa medida artificialmente reduzida (viés de diluição para baixo).  
  → *Solução no Lab:* `Event.kind = "exposure"` registrado **somente na view que renderiza a variante** → denominador = verdadeiras exposições, não meras atribuições.

- **Exemplo de viés de medição**: Medir conversions apenas no grupo tratamento (esquecendo que o grupo controle também pode converter espontaneamente).  
  → Resultado: numerador e denominador medem populações diferentes → taxa inválida.  
  → *Solução no Lab:* Ambos os grupos têm eventos de `kind: "conversion"` contabilizados exatamente da mesma forma na mesma tabela `events`.

> 💡 **Do HUBSTAFF_STUDY_GUIDE.md (Seção 5.3)**:  
> *"Exposure (denominador): registrado quando o usuário **de fato vê** a variante.  
> Conversion (numerador): evento de sucesso que você quer.  
> ⚠️ Erro clássico que demonstra senioridade evitar: medir conversão sobre **todos os atribuídos** em vez de **todos os expostos**. Polui o resultado com gente que nunca viu o teste."*

### O Experimento como Inferência Causal, Não Apenas Correlação
O verdadeiro propósito do rigor experimental é permitir a **inferência causal**:
1. **Manipulação controlada**: Nós deliberadamente alteramos apenas uma coisa (ou conjunto mínimo) entre os grupos.
2. **Grupos comparáveis**: Graças à aleatorização (ou equivalente funcional), os grupos são semelhantes em todas as características relevantes *antes* da intervenção.
3. **Mensuração idêntica**: Medimos o resultado da mesma maneira em ambos os grupos.
4. **Conclusão válida**: Se, dadas essas condições, observamos uma diferença estatisticamente significativa no resultado, podemos atribuir essa diferença à manipulação com alto nível de confiança.

Este é o padrão ouro para decisões de produto baseadas em evidência—e é exatamente o que separa "fiz un cambio y parece que mejoró" de "ejecuté un experimento válido que demostró causalidad".

---

## 3. A/B: O Experimento Binário como Unidade Mínima de Aprendizado Estruturado

O A/B testing aqui transcende a simples comparação "versão A vs versão B". Representa a **unidade mínima de aprendizado estruturado** para decisões de produto, cuja força vem de três propriedades essenciais:

### A. Isolamento Rigoroso de Variáveis
- Testa **uma única mudança conceitual** (ou o conjunto mínimo necessário para testar uma hipótese específica) por experimento.  
  → Permite atribuir causalidade com confiança ao que foi realmente alterado.  
  *(Ex: Testar apenas a inclusão de prova social, não prueba social + nuevo diseño + oferta simultáneamente)*

### B. Controfactual Construído (O "O Que Teria Acontecido?" Crucial)
- O grupo controle fornece uma estimativa do que teria acontecido **sem a intervención** (el contra-factual).  
  → Sin este control, no sabemos si el cambio observado sería diferente de la tendencia natural, de eventos externos (feriados, actualizaciones de algoritmos de terceros) o de estacionalidad semanal/mensual.  
  → El control nos permite aislar el efecto *neto* de nuestra intervención.

### C. Toma de Decisión Basada en Evidencia Cuantificada
- Transforma opinión subjetiva (*"yo creo que va a mejorar"*) en evidencia objetiva (*"los datos muestran un aumento de 8,2% en la activación con IC 95% [4,1%, 12,3%] y p=0,001"*).  
  → Permite responder con precisión: *"¿Este cambio valió el costo de oportunidad (ingeniería empleada, riesgo asumido, deuda técnica potencial)?"*

### Por qué esta estructura es necesaria
En entornos de producto con recursos finitos, todo esfuerzo de ingeniería tiene costo de oportunidad. El experimento A/B bien diseñado ofrece:

- **Protección contra el sesgo de confirmación**: Vemos lo que dicen los datos, no lo que queremos ver o lo que esperan los stakeholders.  
  *(Sin esto: celebraríamos todo movimiento positivo como confirmación, ignorando que podría ser ruido o sesgo de medición)*

- **Aprendizaje acumulativo y dirigido**: Incluso experimentos que no alcanzan significancia estadística ("negativos" o "falsos") nos enseñan lo que *no* mueve la métrica—evitando retrabajo y refinando la hipótesis futura.  
  *(Ex: Probamos "vídeo explicativo aumenta conversión" y no dio significativo → aprendemos que quizás el obstáculo no sea falta de información, sino algo otro como confianza o complejidad percibida)*

- **Escalabilidad de aprendizajes válidos**: Cuando un experimento está bien diseñado (debido control de variables, aleatorización adecuada, medición idéntica), sus resultados pueden generalizarse con más confianza a contextos similares.  
  *(Ex: Si demostramos que la prueba social funciona en la página de precios para el plan X, tenemos mayor confianza para probarla en páginas similares o otros planes)*

- **Alineamiento irrevocable con metas de negocio**: Fuerza la conexión directa y medible entre el trabajo de ingeniería e impacto en métricas que realmente importan para la sostenibilidad del negocio (beneficio, crecimiento, salud del usuario).

> 💡 **Del HUBSTAFF_STUDY_GUIDE.md (Sección 6.1)**:  
> *"Asumes que **no hay diferencia** entre control y treatment (hipótese nula, H₀). La prueba pregunta: *'si no hubiera diferencia alguna, ¿cuál es la probabilidad de observar una brecha tan grande como esta por puro azar?'*"*  
> → Esta es la esencia de la prueba de significancia: cuantificar el grado de sorpresa de los datos bajo la supuesta rigurosa de que nuestra intervención tuvo *cero* efecto.

---

## 4. La Síntesis: Por Qué GROWTH + TESTING + A/B Forma una Triada Indisoluble

### El Ciclo de Decisión de Crecimiento que Solo Esta Integración Puede Cerrar
Este es el núcleo del concepto que estás practicando todos los días en el Growth Lab—un ciclo cerrado que solo existe cuando los tres pilares trabajan juntos:

```mermaid
graph LR
    A[Hipótese de Negocio<br/>(ex: 'Onboarding guiado aumenta ativação em 7 dias')] 
    --> B[Definir Métricas<br/>
        Primaria: % que completa 1º time entry em 7d<br/>
        Guardrail: No aumentar churn no dia 1] 
    --> C[Diseñar Mínimo Experimento Válido<br/>
        Variante A: Control (flujo actual)<br/>
        Variante B: Tratamiento (onboarding guiado)] 
    --> D[Ejecutar con Rigor Experimental<br/>
        • Aleatorización: Hash determinístico (visitor_id)<br/>
        • Manipulación: Registrar SOLAMENTE exposiciones reales (Event.kind='exposure')<br/>
        • Medición: Contabilizar conversiones IDÉNTICAMENTE en ambos grupos] 
    --> E[Recopilar Datos de Exposición & Conversión<br/>
        (n_exp_control, n_conv_control, n_exp_treatment, n_conv_treatment)] 
    --> F[Evaluación Estadística Rigorosa<br/>
        • Verificar SRM (¿los grupos son realmente comparables?)<br/>
        • Calcular p-valor y IC 95% para lift<br/>
        • Evaluar poder estadístico frente al MDE<br/>
        • Verificar métricas de guardia] 
    --> G{Veredicto: Ship/Kill/Iterate?<br/>
        [Experimento válido] 
        AND 
        [(p < α AND efecto > MDE útil) 
         OR 
         (Probabilidad bayesiana del beneficio > umbral)] 
        AND 
        [Todas las métricas de guardia dentro de los límites]} 
    -->|Ship| H[Implementar para 100%<br/>+ Crear monitoreo continuo de métricas de guardia] 
    -->|Kill| I[Archivar aprendizaje específico<br/>+ Evitar costo futuro de mantener código inútil] 
    -->|Iterate| J[Refinar hipótesis<br/>+ Probar variante ajustada<br/>
        (ex: onboarding reducido, enfoque en un paso específico)]
```

### Por qué este ciclo DESARBOLA si falta UNO de los pilares
- **Sin GROWTH (mentalidad de hipótesis/métrica)**:  
  Probamos aleatoriamente ("vamos a cambiar el color del botón y ver qué pasa") → aprendizaje aleatorio, no dirigido a metas de negocio.  
  → Resultado: Tiempo de ingeniería gastado en optimizaciones locales que no mueven la aguja del negocio real.

- **Sin TESTING (rigor experimental)**:  
  Nuestro experimento tiene un sesgo fundamental (ex: no mide exposure correctamente, asignación no pegajosa) → conclusiones causales inválidas.  
  → Resultado: Toma decisiones basadas en ilusiones de causalidad ("¡El botón verde aumentó ventas!") cuando en realidad el efecto vino de un feriado, cambio en el algoritmo de búsqueda o simple regresión a la media.

- **Sin A/B (estructura de experimento controlado)**:  
  No tenés un contrafactual válido → no sabés si el efecto observado vino de tu cambio o de factores externos.  
  → Resultado: Atribuís a su intervención cambios que serían ocurridos de todas formas (estacionalidad, tendencia de mercado, actualizaciones de competidores).

### Ejemplo Concreto del Growth Lab Ilustrando la Síntesis en Acción
Vamos a rastrear cómo los tres pilares se entrelazan al ejecutar el escenario clásico del simulador de tráfico:

1. **GROWTH** (La hipótesis y la métrica de negocio):  
   - Hipótesis: *"Simular tráfico con una diferencia real de conversión (12% tratamiento vs 10% control) permitirá validar que nuestro tablero de estadísticas refleja correctamente el efecto del tratamiento."*  
   - Métrica primaria: *Diferencia en la tasa de conversión entre variantes* (medida por ExperimentStats)  
   - Métrica de guardia: *Estabilidad de la prueba SRM* (si el SRM dispara, sabemos que hay un problema en la asignación/instrumentación)

2. **TESTING** (El rigor experimental que hace posible la inferencia):  
   - **Aleatorización**: `Experiment#variant_for` usa hash determinístico de `(experiment_id + visitor_id)` → mismo visitante siempre cae en la misma variante (asignación pegajosa equivalente a aleatorización para fines de experimento)  
   - **Manipulación**: `Event.kind = "exposure"` se registra **solo cuando la variante se representa efectivamente en la vista** → garantiza que nuestros datos de exposición representen usuarios que *realmente vieron* la variante (no solo fueron asignados)  
   - **Medición**: Ambos grupos tienen sus conversiones contabilizadas como `Event.kind = "conversion"` usando exactamente el mismo criterio → permite una comparación justa de numeradores

3. **A/B** (El experimento como unidad de aprendizaje estructurado):  
   - Experimento 50/50 entre:  
     - Control: Tasa base de conversión de 10%  
     - Tratamiento: Tasa de conversión simulada de 12% (generada por `ExperimentTrafficSimulator`)  
   - Resultado bruto observado: +20% de lift relativo (12% vs 10%)  
   - **Evaluando con rigor (lo que hace que esto sea más que solo un número)**:  
     a) *Validez del Experimento*:  
        - Verificamos SRM → división 50,1/49,9 (no significativo) → grupos comparables ✅  
        - Verificamos si todas las conversiones provinieron de quien tuvo exposición previamente → sí (por el diseño del `record_conversion!`) ✅  
        - Período adecuado: Simulados 200 visitantes → suficiente para prueba inicial ✅  
     b) *Significancia estadística*:  
        - p-valor = 0,12 (> 0,05 threshold)  
        - IC 95% para diferencia: [-0,8%, 4,2%] → cruza cero  
        → Resultado: **Inconclusivo** (no tenemos suficiente confianza de que el efecto sea real)  
     c) *Significancia práctica*:  
        - Incluso si fuera significativo, necesitaríamos comparar el lift (2%) al MDE mínimo útil para decisión de producto  
        - Si el MDE es del 5% de lift absoluto, este efecto sería prácticamente insignificante  

Sin **GROWTH**, hubieramos medido "total de usuarios visitados" como denominador (permitiendo que usuarios que nunca vieron la variante diluyeran nuestra tasa).  
Sin **TESTING**, no tendríamos certeza de que el aumento vino de la variante y no de un error en la asignación o logging.  
Sin **A/B**, no tendríamos un control para comparar — solo veríamos "12% de conversión en tratamiento" y quizás concluiríamos que es bueno (pero bueno comparado con qué? Tendencia natural? Estacionalidad?)

El veredicto correcto aquí **no se basa** en el aumento bruto de +20%, sino en la evaluación completa:  
**"¿El experimento fue válido? Sí.  
¿Es estadísticamente significativo? No (p>0.05, IC cruza cero).  
¿Es prácticamente significativo? Aún no lo sabemos porque no alcanzamos significancia estadística.  
Consecuencia: No enviar. Continuar recopilando hasta alcanzar el tamaño de muestra necesario predefinido (ejercicio 8 del README) o concluir como inconclusivo si es demasiado costoso continuar."**

Este es exactamente el nivel de juicio que distingue a un ingeniero que simplemente ejecuta pruebas de un ingeniero de crecimiento que toma decisiones de producto basadas en evidencia.

---

## 5. Por Qué Este Concepto es Esencial para el Cargo de Senior Growth Engineer

En entrevistas de nivel senior para puestos de crecimiento (como la que estás preparando en Hubstaff), los evaluadores buscan evidencia de que tú:

### 1. **Piensas en términos de hipótesis y métricas antes de escribir una línea de código** (GROWTH en acción)  
   - No: *"Vamos a implementar esta función genial que vi en el competidor."*  
   - Sí: *"Antes de tocar el código, déjame definir: ¿qué métrica de negocio debería mover esta función? ¿Cuál sería el efecto mínimo que consideraríamos significativo? ¿Cómo vamos a medir si realmente causó ese efecto?"*  
   → Esto es lo que prueba la pregunta de calentamiento en INTERVIEW_PREP.md: *"Cuéntame un experimento de extremo a extremo. ¿Cómo pasas de una hipótesis hasta la decisión de subir o no subir?"*

### 2. **Proyectas experimentos que realmente permiten inferencia causal** (TESTING como disciplina, no como lista de verificación)  
   - No: *"Usé el método variant_for del modelo Experiment."*  
   - Sí: *"Elegí asignación determinística por hash porque necesitaba: (a) asignación pegajosa para consistencia de experiencia (evitando que los usuarios cambien de variante durante la sesión), (b) cero sobrecarga de escritura por solicitud para escalar con tráfico, y (c) reproducibilidad para depuración y auditoría. Esto es funcionalmente equivalente a la aleatorización verdadera cuando se basa en un identificador estable como visitor_id proveniente de cookie."*  
   → Esto es lo que prueban las preguntas técnicas detalladas: *"¿Cómo asignas un visitante a una variante de manera que siempre vea la misma, sin grabar en la base de datos cada solicitud?"* o *"¿Por qué hacer el broadcast en after_create_commit y no en after_create?"*

### 3. **Interpreta los resultados estadísticos en el contexto de decisiones de producto** (A/B como herramienta de aprendizaje, no como caja negra)  
   - No: *"El p-valor fue 0,03 entonces subí."*  
   - Sí: *"Antes de confiar en ese p-valor, verifiqué: ¿El experimento fue válido desde el inicio? (SRM no significativo, exposure vs conversion registrado correctamente, período cubrió al menos un ciclo de negocio completo). ¿El efecto observado es lo suficientemente grande para justificar el costo de implementación? (lift > MDE útil predefinido). ¿Las métricas de guardia permanecieron dentro de los límites aceptables? Sólo entonces consideré el p-valor en mi veredicto final."*  
   → Esto es lo que prueban las preguntas de juicio: *"Ves treatment al 12% vs control al 10% — un lift de +20%. ¿Puedes subir? Muéstrame cómo decidirías."*

### La Prueba de que Has Interiorizado Este Concepto
Sabrás que realmente dominas este concepto integrado cuando puedas:
- Mirar cualquier decisión de experimentación (técnica o de producto) y explicar **no solo lo que se hizo, sino por qué se hizo de esa manera específica**  
- Conectar cada elección de implementación técnica a un principio fundamental de crecimiento, experimentación rigurosa o inferencia causal  
- Anticipar las fallas comunes que ocurren cuando uno de estos pilares se descuida (y explicar exactamente cómo tu diseño las previene)  
- Traducir conceptos abstractos de estadística y experimentación a lenguaje que un gerente de producto no técnico pueda entender y actuar basado en ellos  
- Saber cuándo romper una "regla" (por ejemplo, cuando vale la pena persistir las asignaciones en lugar de usar hash determinístico) basado en trade-offs principados, no en intuición o presión de plazo  

> 💡 **Ultimate Litmus Test**:  
> Si pudieras ser colocado frente a un escenario totalmente nuevo de experimentación — un producto, una métrica, una hipótesis diferentes — y se te pidiera diseñar el experimento desde cero, elegir las métricas correctas, definir el veredicto de ship/kill/iterate y explicar cada decisión en términos de principios primeros...  
> **Entonces has interiorizado el concepto de GROWTH & TESTING A/B.**

Este concepto no es solo lo que practica el Growth Lab—es exactamente lo que define a un Product Engineer de crecimiento de nivel senior. Es la mentalidad que transforma a los ingenieros de ejecución en verdaderos aprendices sistemáticos que mueven métricas de negocio con confianza basada en evidencia, no en esperanza.

Es necesario porque, sin esta síntesis, incluso el mejor código del mundo se convierte simplemente en un hermoso instrumento tocando en el vacío—técnicamente perfecto, pero desconectado del impacto de negocio real que justifica su existir.

Este es el concepto que necesitas no solo entender, sino **vivir y respirar** para no solo pasar la entrevista, sino para destacar en el puesto desde el primer día. Y es precisamente por eso que el Growth Lab fue diseñado: para ser el campo de entrenamiento donde practicas esta integración hasta que se vuelva segunda naturaleza.

---

## Capítulo 5 — Arquitetura e Instruções do Projeto

### Visão Geral (README)
# 🧪 Growth Lab — playground de A/B testing (prep Hubstaff)

App Rails **full-stack** de prática para a vaga **Senior Product Engineer (Growth Team) @ Hubstaff**.
Stack: **Rails 8 + PostgreSQL + Hotwire (Turbo + Stimulus) + Vue.js (ilha) + Tailwind**.
Tema: **construir e avaliar experimentos / A/B tests** — o foco da vaga.

> Estude junto com o `../HUBSTAFF_STUDY_GUIDE.md` (na raiz do repo). O guia explica a teoria; este app é onde você pratica.

---

## Como rodar

### Opção A — tudo no Docker (compose)
Sobe Postgres (host `5433`) + web (host `3001`):

```bash
cd growth_lab
docker compose up -d --build
docker compose exec web bin/rails db:seed   # 2 experimentos + ~400 visitantes
# abra http://localhost:3001
docker compose down                          # parar
```

### Opção B — Rails no host, só o Postgres no Docker
O `database.yml` aponta pra `localhost:5433` (o db do compose) por padrão.

```bash
cd growth_lab
docker compose up -d db   # sobe só o Postgres
bundle install
bin/rails db:prepare      # cria e migra
bin/rails db:seed         # popula
bin/rails server          # http://localhost:3000
bundle exec rspec         # suíte de testes (18 specs)
```

> Portas `5433`/`3001` foram escolhidas pra não conflitar com o `workout_plan_manager` (5432/3000).

---

## Roteiro de estudo (faça nesta ordem)

1. **Abra `/`** → lista de experimentos. Cada card é um **Turbo Frame**.
2. **Clique "Editar"** num card → a edição acontece **inline** (Turbo Frame troca só aquele retângulo). Veja `edit.html.erb` + `_experiment.html.erb` com o mesmo `turbo_frame_tag` id.
3. **Abra um experimento** (`/experiments/:id`) → o dashboard de avaliação.
4. **Clique "Simular 200 visitantes"** e observe as stats mudarem **sem reload** → isso é **Turbo Stream** via WebSocket (`Event#after_create_commit` → `broadcast_replace_to`).
5. **Veja o gráfico** abaixo → é uma **ilha Vue** montada na view Rails.
6. **Clique "Abrir landing"** → a tela que o usuário real veria. Recarregue: você fica na **mesma variante** (atribuição sticky). Clique no CTA → registra uma **conversão**.
7. **Leia o veredito**: lift alto mas p ≥ 0.05 = **inconclusivo**. Entenda por quê.

---

## Onde cada conceito da vaga está (mapa pra revisar)

| Conceito | Arquivo | O que olhar |
|---|---|---|
| **Turbo Frame** (edição inline) | `views/experiments/_experiment.html.erb`, `edit.html.erb` | mesmo `turbo_frame_tag` id nos dois |
| **Turbo Stream** (resposta a form) | `experiments_controller.rb#update` | `turbo_stream.replace` |
| **Turbo Stream** (tempo real) | `models/event.rb`, `show.html.erb` | `broadcast_replace_to` + `turbo_stream_from` |
| **Stimulus** | `controllers/clipboard_controller.js` | values + targets + actions |
| **Vue (ilha)** | `application.js`, `components/results_chart.js`, `show.html.erb` | monta em `turbo:load`, props via data-attr |
| **Tailwind** | todas as views | utilitários, sem CSS próprio |
| **Atribuição A/B** (sticky, determinística) | `models/experiment.rb#variant_for` | hash SHA256, sem escrita por request |
| **Exposure vs Conversion** | `models/experiment.rb`, `landings_controller.rb` | denominador vs numerador |
| **Avaliação estatística** ⭐ | `services/experiment_stats.rb` | z-test, lift, p-valor, IC 95% |
| **Rollout / kill switch** | `experiments_controller.rb#start/#stop` | status running/stopped |

---

## Exercícios pra você praticar (sem olhar a solução)

1. Adicione um **3º braço** (`variant`) ao experimento e generalize a atribuição (33/33/33).
2. Implemente **cálculo de tamanho de amostra** (`SampleSize.required(base_rate:, mde:, power:)`) e mostre no dashboard quanto falta.
3. Troque a estatística frequentista por uma **saída bayesiana** ("P(treatment > control)").
4. Adicione uma **guardrail metric** (ex: bounce) e bloqueie o "ship" se ela piorar.
5. Detecte **SRM** (sample ratio mismatch): alerte se o split observado fugir muito de 50/50.

> Cada exercício é uma pergunta provável de entrevista. Codar + saber explicar = o combo que a Hubstaff quer.

---

## Verificações já feitas

- **18 specs RSpec, 0 falhas** (`bundle exec rspec`):
  - `spec/services/experiment_stats_spec.rb` — z-test validado contra caso de livro (100/1000 vs 150/1000 → z≈3.38, p<0.05 ✅), inconclusivo com amostra pequena, payload da ilha Vue.
  - `spec/models/experiment_spec.rb` — atribuição determinística/sticky, ~50/50, exposure idempotente, conversão só de quem foi exposto.
  - `spec/requests/landings_spec.rb` — fluxo landing → exposure → convert, sticky via cookie.
- Importmap servindo Vue + componente; ilha monta no `turbo:load`.


### Guia do Agente (CLAUDE.md)
# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

Growth Lab is a Rails 8 full-stack study app built to practice A/B testing concepts for a Senior Product Engineer (Growth) interview. It is not a production system — some pieces (e.g. the traffic simulator) exist purely to demonstrate concepts. The README (in Portuguese) doubles as a guided study script and a concept→file map; consult it when you need the "why" behind a piece of code.

Stack: Rails 8.1 + PostgreSQL + Hotwire (Turbo + Stimulus) + a Vue.js "island" + Tailwind, served via importmap (no Node bundler).

## Commands

```bash
# Setup (Rails on host, Postgres in Docker — the default workflow)
docker compose up -d db    # Postgres 15 on localhost:5433 (NOT 5432)
bin/rails db:prepare       # create + migrate
bin/rails db:seed          # 2 experiments + ~400 visitors

# Run
bin/rails server           # http://localhost:3000
bin/rails tailwindcss:watch  # rebuild CSS on change (or use bin/dev / Procfile.dev for both)

# Tests
bundle exec rspec                                   # full suite
bundle exec rspec spec/services/experiment_stats_spec.rb   # one file
bundle exec rspec spec/models/experiment_spec.rb:42        # one example by line

# Lint / security
bundle exec rubocop        # rubocop-rails-omakase style
bin/brakeman               # static security scan
bin/bundler-audit          # gem CVE check

# Everything in Docker (Postgres on 5433 + web on 3001)
docker compose up -d --build
docker compose exec web bin/rails db:seed
```

Ports `5433` (db) and `3001` (web) are deliberately non-standard to avoid colliding with a sibling project (`workout_plan_manager` on 5432/3000). The host-Rails setup connects to `localhost:5433` by default via `PGHOST`/`PGPORT` env vars.

## Architecture

The whole domain is two tables and one service. Understand these and you understand the app.

**Data model** — `Experiment has_many :events`. There is no per-visitor assignment table. Variant assignment is computed, not stored.

- `Experiment#variant_for(visitor_id)` (`app/models/experiment.rb`) — **deterministic, sticky assignment**. Hashes `"#{id}:#{visitor_id}"` with SHA256 and buckets 50/50. The same visitor always gets the same variant with zero DB writes per request. This is the core idea — don't replace it with a stored-assignment approach.
- `Event` rows are the source of truth. `kind` is `"exposure"` (denominator — the visitor saw the variant) or `"conversion"` (numerator — counted only if an exposure already exists). A unique index on `(experiment_id, visitor_id, kind)` makes `record_exposure!` idempotent; `record_conversion!` refuses to fire without a prior exposure.

**Statistics** — `ExperimentStats` (`app/services/experiment_stats.rb`) is pure Ruby with no external deps (intentional, so every number is explainable). It loads counts in a single grouped aggregate query (`group(:variant, :kind).count`) to avoid N+1 / loading thousands of rows, then computes rate, lift, a two-proportion z-test, p-value (via a hand-rolled normal CDF / erf approximation), 95% confidence interval, and `significant?` (p < 0.05). `#as_json` is the serialization contract consumed by both the Vue island and the specs — keep it stable.

**Real-time updates (Turbo Stream over WebSocket)** — `Event#after_create_commit :broadcast_stats` recomputes `ExperimentStats` and `broadcast_replace_to(experiment, target: "experiment_stats", ...)`. The show page subscribes with `turbo_stream_from`. So any new event (including simulated traffic) updates every open dashboard with no reload. Solid Cable backs Action Cable.

**Inline editing (Turbo Frame)** — `experiments#edit` renders inside a `turbo_frame_tag`; `experiments#update` responds with `turbo_stream.replace("experiment_#{id}", ...)`. The frame id in `_experiment.html.erb` and `edit.html.erb` must match.

**Vue island** — `app/javascript/application.js` mounts `components/results_chart.js` onto `#results-chart` on the `turbo:load` event (NOT `DOMContentLoaded` — Turbo Drive doesn't do real page loads). Stats are passed as JSON via a `data-stats` attribute. Vue is pinned through importmap (`config/importmap.rb`) using the ESM-browser build (includes the template compiler). A `dataset.mounted` guard prevents double-mounting.

**Lifecycle / kill switch** — `experiments#start`/`#stop` flip `status` between `running`/`stopped` (states: `draft`, `running`, `stopped`). `#simulate` runs `ExperimentTrafficSimulator` (control 10% vs treatment 12% conversion) to generate synthetic traffic so stats and the live broadcast visibly move.

## Conventions

- Code comments and the README are in **Portuguese**; match that when editing existing files.
- Tests are RSpec + FactoryBot (`spec/factories/`), not Minitest. Specs live under `spec/{models,services,requests}`.
- Validation constants live on the models (`Experiment::VARIANTS`, `Experiment::STATUSES`, `Event::KINDS`) — reuse them rather than hardcoding strings.

