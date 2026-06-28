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
