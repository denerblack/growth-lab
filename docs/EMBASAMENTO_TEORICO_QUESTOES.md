# Embasamento Teórico Definitivo: Growth Engineering & Testing A/B

> Fundamentação científica, matemática e estratégica para dominar as questões de entrevista de Senior Product Engineer (Growth).

---

## Introdução: A Mente do Engenheiro de Growth Sênior

Em entrevistas de nível sênior, **saber implementar é apenas 30% da avaliação**. Os outros 70% residem na sua capacidade de justificar escolhas sob os prismas do **rigor estatístico**, da **inferência causal** e do **impacto pragmático de negócio**. 

Este documento traduz a mecânica por trás do código do *Growth Lab* (Rails 8, Hotwire, PostgreSQL) nas teorias fundamentais da ciência de dados e da experimentação de produto.

---

## Questão 1 — O Ciclo de Vida do Experimento (Ponta a Ponta)

> *"Me conta um experimento de ponta a ponta. Como você vai de uma hipótese até a decisão de ship?"*

### 🔬 Embasamento Teórico: O Método Hipotético-Dedutivo (Popper) no Funil AARRR
A experimentação de produto não nasce da intuição, mas do **método científico popperiano**: formulamos hipóteses falsificáveis e desenhamos testes cujo objetivo primário é tentar *refutar* nossas premissas.

#### A Estrutura Teórica Canônica:
1. **Formulação Hipotética:** Conecta uma intervenção no produto a uma métrica de funil de Dave McClure (Aquisição, Ativação, Retenção, Receita, Indicação).
   * *Sintaxe científica:* "Acreditamos que **[Intervenção X]** para **[População Y]** causará **[Impacto Z]** na **[Métrica Primária M]**."
2. **Dimensionamento Amostral Pré-Teste:** Antes de qualquer exposição, calcula-se o tamanho de amostra $n$ necessário para garantir poder estatístico ($1-\beta = 80\%$) e controlar falsos positivos ($\alpha = 5\%$).
3. **Isolação e Randomização:** Separação estrita entre Controle ($A$, baseline do sistema) e Tratamento ($B$, intervenção experimental).
4. **Coleta Causal Idempotente:** Registro segregado de *Exposures* (denominador) e *Conversions* (numerador).
5. **Auditoria Pré-Veredito (Validation Gate):** Verificação obrigatória de **SRM** (*Sample Ratio Mismatch*) e integridade de **Guardrail Metrics**.
6. **Veredito Estatístico:** Análise bicaudal de p-valor e verificação de não-cruzamento do zero no Intervalo de Confiança de 95% da diferença.

---

## Questão 2 — Atribuição Determinística vs. Estado Persistido

> *"Como você atribui um visitante a uma variante de forma que ele sempre veja a mesma, sem gravar no banco a cada request?"*

### 🧮 Embasamento Teórico: Funções de Dispersão Criptográfica Uniforme (*Uniform Cryptographic Hashing*)

No padrão convencional de sistemas web não-especializados, a atribuição de teste A/B é feita via `rand()` e persistida em uma tabela `assignments(user_id, variant)`. Em escala sênior, isso é considerado um anti-pattern devido à saturação de I/O de banco e latência de rede.

#### A Matemática do Hash SHA-256 no Growth Lab:
$$h = \text{SHA256}(\text{experiment\_id} \mathbin{\Vert} \text{visitor\_id})$$
$$\text{bucket} = (\text{int}(h_{0..7}) \pmod{100})$$

1. **Propriedade de Pseudo-Aleatoriedade Uniforme:** Uma função de hash criptográfica ideal comporta-se como um *oráculo aleatório*. A probabilidade de qualquer identificador cair em um bucket $k \in [0, 99]$ é estritamente $P(k) = \frac{1}{100}$.
2. **Idempotência Criptográfica (Stickiness Perfeita):** Sendo determinística, $f(\text{exp\_id}, \text{user\_id})$ *sempre* produzirá o mesmo bucket ao longo do tempo. O usuário jamais sofrerá **Flicker** (*Flash of Unstyled/Inconsistent Content*).
3. **Complexidade Algorítmica:** Custos computacionais reduzidos a $O(1)$ na CPU da aplicação web, resultando em **zero operações de gravação no banco de dados** por carregamento de página.

---

## Questão 3 & 4 — Exposure vs. Conversion (Integridade do Denominador)

> *"Qual a diferença entre exposure e conversão? Por que uma conversão só deve contar para quem já foi exposto?"*

### 📐 Embasamento Teórico: Inferência Causal e Intenção de Tratamento (*ITT*) vs. Tratamento no Tratado (*TOT*)

Um dos erros mais graves e frequentes na indústria de Growth é o cálculo da taxa de conversão dividindo conversões pelo *total de usuários na base* ou *total de usuários atribuídos via flag*.

#### Teoria da Diluição Amostral:
Seja $N_{\text{atribuido}}$ o conjunto de usuários sob a regra de roteamento, mas apenas $N_{\text{exposto}} \subset N_{\text{atribuido}}$ renderizou a tela da variante.
* Se calcularmos $\hat{p}_{\text{errado}} = \frac{C}{N_{\text{atribuido}}}$, estamos inserindo no denominador ruído de indivíduos cuja probabilidade de conversão não sofreu nenhuma influência causal do teste.
* Isso causa uma **subestimação severa do tamanho do efeito real**, achatando a curva de diferença e destruindo o poder estatístico do teste.

#### Contrato de Domínio (*Source of Truth*):
No *Growth Lab*, a entidade `Event` impõe integridade referencial e lógica:
* `kind: "exposure"` = Denominador estrito. Idempotente garantido por índice único `(experiment_id, visitor_id, kind)`.
* `kind: "conversion"` = Numerador estrito. O método `record_conversion!` exige validação prévia de existência de uma *exposure*. Sem exposição prévia, a conversão é cientificamente nula.

---

## Questão 5, 6 & 7 — O Teste Z de Duas Proporções, P-valor e Intervalo de Confiança

> *"Você vê tratamento com 12% vs. controle com 10% (+20% lift). Pode subir? Explique o z-test e o p-valor."*

### 📊 Embasamento Teórico: Inferência Frequentista e o Teorema do Limite Central (TLC)

Um *lift* relativo de +20% é uma **estimativa pontual** puramente descritiva. Em amostras pequenas, essa variação ocorre perfeitamente por acaso de amostragem.

#### 1. A Mecânica do Teste Z de Duas Proporções
Assumindo a Hipótese Nula ($H_0: p_t - p_c = 0$), a diferença das proporções amostrais segue uma distribuição normal centrada em zero com erro-padrão combinado (*pooled standard error*):

$$\hat{p}_{\text{pool}} = \frac{C_c + C_t}{N_c + N_t}$$

$$SE_{\text{pool}} = \sqrt{\hat{p}_{\text{pool}}(1 - \hat{p}_{\text{pool}})\left(\frac{1}{N_c} + \frac{1}{N_t}\right)}$$

$$Z = \frac{\hat{p}_t - \hat{p}_c}{SE_{\text{pool}}}$$

#### 2. A Definição Exata de P-valor (O que falar para um PM)
O p-valor é a probabilidade de observar uma diferença de proporções **tão grande ou maior do que a observada**, assumindo estritamente que as duas variantes são idênticas ($H_0$ é verdadeira).
* *Armadilha clássica a refutar:* O p-valor **NÃO** é a probabilidade de a variante B ser melhor do que a A. É a probabilidade dos dados sob a premissa de inexistência de efeito.

#### 3. Supremacia do Intervalo de Confiança (IC 95%)
Enquanto o p-valor comprime a realidade em um binário (*significativo vs. não*), o IC 95% revela a **magnitude plausível do efeito e sua incerteza**:

$$IC_{95\%} = (\hat{p}_t - \hat{p}_c) \pm 1.96 \cdot SE_{\text{unpooled}}$$

* **Regra de Decisão Sênior:** Se o intervalo $[L_{\text{inf}}, L_{\text{sup}}]$ cruzar o zero (exemplo: $[-0.5\%, +4.5\%]$), o teste é cientificamente **inconclusivo**, mesmo que o p-valor aparente estar próximo da borda. Só se comemora ganho quando $L_{\text{inf}} > 0$.

---

## Questão 8 — Dimensionamento Amostral (*Sample Size*) e Poder

> *"Seu experimento ainda não é significativo. Como saber quantos visitantes faltam?"*

### ⚡ Embasamento Teórico: Análise de Poder Estatístico (*Statistical Power Analysis*)

Rodar um experimento por tempo indefinido até "dar significativo" é uma violação metodológica. O tamanho amostral $n$ por braço é determinado **a priori**:

$$n \approx \frac{(Z_{1-\alpha/2} + Z_{1-\beta})^2 \cdot 2 \cdot p(1-p)}{MDE^2}$$

* **$p$ (Base Rate):** Taxa de conversão atual do sistema.
* **$MDE$ (*Minimum Detectable Effect*):** O menor ganho percentual absoluto que justifica o custo de engenharia de colocar a nova feature em produção.
* **$\alpha = 0.05$:** Tolerância a Falso Positivo (Erro Tipo I). $Z_{0.975} = 1.96$.
* **$1-\beta = 0.80$ (Poder):** Probabilidade de detectar o efeito se ele realmente existir (Erro Tipo II $\beta = 20\%$). $Z_{0.80} = 0.84$.

> 💡 **Relação Quadrática Inversa:** Se você reduzir o MDE pela metade (querer detectar +2% em vez de +4%), precisará de **4 vezes mais tráfego**.

---

## Questão 9 — *Peeking* e o Problema de Múltiplas Comparações

> *"O que é 'peeking' e múltiplas comparações? Como evitar se enganar?"*

### 🚨 Embasamento Teórico: Inflação da Taxa de Erro da Família (*Family-Wise Error Rate - FWER*)

1. **O Pecado do Peeking (Espionagem Contínua):**
   Se você monitora o dashboard em tempo real e decide parar o experimento no minuto exato em que o p-valor bate $0.049$, sua taxa real de falso positivo não é $5\%$, mas sim:
   $$P(\text{Erro Tipo I Acumulado}) = 1 - (1 - \alpha)^k$$
   Com apenas 10 checagens ao longo de uma semana, a chance de declarar uma variante vitoriosa por puro ruído salta para **~40%**.
   * *Soluções Sênior:* Adotar **Testes Sequenciais** (*Pocock / O'Brien-Fleming Boundaries*) ou **Abordagem Bayesiana**.

2. **Múltiplas Comparações (*Torturing the Data*):**
   Testar 20 métricas secundárias simultaneamente garante matematicamente que ao menos 1 dará significativa por sorte ($20 \times 0.05 = 1.0$).
   * *Solução Sênior:* Aplicar a **Correção de Bonferroni** ($\alpha_{\text{ajustado}} = \frac{\alpha}{m}$) ou definir rigorosamente uma única *Métrica Primária* antes do lançamento.

---

## Questão 10 — SRM (*Sample Ratio Mismatch*)

> *"O que é SRM e por que ele invalida um experimento?"*

### 🛡️ Embasamento Teórico: Teste Qui-Quadrado de Aderência ($\chi^2$ Goodness-of-Fit)

Se o seu roteamento foi configurado para 50/50, mas após 100k visitantes você observa $52.800$ no Controle e $47.200$ no Tratamento, o teste estatístico de conversão está **invalidado**.

#### A Detecção do SRM:
$$\chi^2 = \sum \frac{(O - E)^2}{E}$$
Se o p-valor do qui-quadrado de tráfego for $p < 0.001$, rejeitamos a hipótese de distribuição normal do tráfego.

#### Causas de Engenharia por trás do SRM:
1. **Latência Seletiva:** A variante B carrega uma lib externa pesada; usuários em conexões 3G lentas fecham a aba antes de disparar o evento de *exposure*.
2. **Crash em Dispositivos Específicos:** Erro de JS no Safari impede a renderização da variante B.
3. **Bots Segregados:** Roteadores de cache CDN distribuindo tráfego sintético desproporcionalmente.

---

## Questão 11 & 12 — Guardrails Metrics e Frequentista vs. Bayesiano

### 🛑 Guardrail Metrics (O Contrapeso de Negócio)
Métricas de proteção impedem a otimização míope de uma etapa do funil em detrimento da saúde sistêmica.
* *Exemplo Hubstaff:* Aumentar a agressividade do paywall no onboarding pode subir a conversão imediata (+15%), mas destruir a retenção no Dia 30 (Guardrail) e disparar chamados no Suporte.

### ⚖️ Frequentista vs. Bayesiano (Visão Executiva)

| Dimensão | Abordagem Frequentista (*ExperimentStats*) | Abordagem Bayesiana (ex: gem `field_test`) |
| :--- | :--- | :--- |
| **Pergunta respondida** | *"Qual a chance de ver esses dados se não houver diferença alguma?"* | *"Qual a probabilidade exata de a Variante B ser superior à A?"* |
| **Sensibilidade a Peeking** | Altamente sensível (exige tamanho amostral fixo a priori). | Imune a peeking (permite leitura contínua e atualização de crenças). |
| **Comunicação Executiva** | Contra-intuitiva para stakeholders não-técnicos. | Altamente intuitiva (*"B tem 94% de chance de vencer"*). |
| **Requisito de Amostra** | Exige grande volume para atingir significância assintótica. | Funciona excelentemente com amostras menores via Distribuição Beta prior. |

---
*Documento gerado como artefato definitivo de estudo para Antigravity / Growth Lab.*
