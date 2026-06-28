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
3. **Comunicar com autoridade**: Capacidade de explicar conceitos estatísticos complexos (p-valor, intervalo de confiança, poder) para stakeholders não-técnicos de forma clara e precisa, usando analogias adequadas sem sacrificar a correção técnica 4. **Tomar decisões principled**: Equilibrar trade-offs entre rigor estatístico e velocidade de aprendizado baseado em princípios, não intuição ou pressão de prazo

4. **Mentorar outros**: Ter fundamento sólido o suficiente para orientar engenheiros júniores sobre armadilhas comuns do A/B testing (peeking, múltiplas comparações, efeito novidade) e como evitá-las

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

