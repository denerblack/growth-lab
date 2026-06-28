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
