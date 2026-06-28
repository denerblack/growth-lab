# Guia Definitivo de Growth Hacking & Experimentos (Rails 8)

Este guia prático e estatístico foi estruturado para servir de referência completa na arquitetura de experimentos e na preparação para vagas de nível Senior Product Engineer (Growth Team).

---

## 1. Glossário Estatístico e Fórmulas Exatas

Para validar experimentos A/B com rigor matemático determinístico, utilizamos as seguintes métricas e cálculos:

* **Exposures (N)**: Total de visitantes únicos expostos a uma determinada variante.
* **Conversions (C)**: Total de visitantes únicos que realizaram a ação de conversão desejada.
* **Conversion Rate (CR - Taxa de Conversão)**: A proporção de sucesso da amostra.
  $$\text{CR} = \frac{C}{N}$$
* **Lift (Ganho Relativo)**: O ganho percentual relativo da Variante (B) em relação ao Controle (A).
  $$\text{Lift} = \left( \frac{\text{CR}_B - \text{CR}_A}{\text{CR}_A} \right) \times 100$$
* **Standard Error (SE - Erro Padrão)**: Mede a precisão e a incerteza da taxa de conversão na amostra.
  $$\text{SE} = \sqrt{\frac{\text{CR} \times (1 - \text{CR})}{N}}$$
* **Z-Score ($z$)**: O número de desvios padrão que separa o desempenho dos grupos experimental e controle.
  $$z = \frac{\text{CR}_B - \text{CR}_A}{\sqrt{\text{SE}_A^2 + \text{SE}_B^2}}$$
* **Teste Z (Z-Test)**: Teste de hipótese estatística que assume distribuição normal para comparar as taxas de conversão de duas amostras independentes e comprovar se a diferença observada é real ou fruto do acaso.
* **P-Value ($p$ - Valor-p)**: A probabilidade de obter o resultado observado assumindo que a Hipótese Nula (nenhuma diferença real) seja verdadeira.
  * **Regra de Ouro**: $p < 0.05$ (significância estatística $\ge 95\%$).
* **Intervalo de Confiança 95% (IC 95%)**: A faixa estimada de valores onde o ganho real do experimento provavelmente se encontra.
  $$\text{IC} = (\text{CR}_B - \text{CR}_A) \pm 1.96 \times \sqrt{\text{SE}_A^2 + \text{SE}_B^2}$$
  * **Regra do Zero**: Se o intervalo cruza o valor $0$ (exemplo: $-1.2\%$ a $+3.4\%$), o resultado é **inconclusivo / empate técnico**, pois matematicamente existe a chance de o impacto real ser nulo ou negativo.
* **SRM (Sample Ratio Mismatch)**: Verificação estatística (via Qui-Quadrado) para confirmar se o tráfego foi distribuído na proporção correta (ex: 50/50). Um desvio indica bugs de rastreamento ou viés na alocação.
* **Sample Size (Tamanho da Amostra)**: Cálculo prévio de tráfego necessário para atingir poder estatístico adequado (geralmente $80\%$) antes de iniciar o teste.
* **Guardrail Metrics (Métricas de Proteção)**: Métricas críticas de negócio (ex: tempo de carregamento, taxa de cancelamento, crashes) monitoradas para garantir que a variante vencedora não degrade o ecossistema geral.

---

## 2. Arquitetura do Projeto Growth Lab (Rails 8)

O projeto `growth_lab` implementa uma engine moderna de experimentação full-stack:

* **Atribuição Determinística (Sticky)**: Sorteio de visitantes feito via hash `SHA256` do ID do usuário ou sessão, garantindo consistência sem sobrecarregar consultas ao banco de dados.
* **Hotwire (Turbo + Stimulus)**: Atualização de elementos dinâmicos na interface. A mensagem de log `Content missing` ocorre como comportamento padrão do Turbo ao tentar buscar fragmentos em um banco de dados recém-criado e ainda vazio.
* **Isla Vue.js**: Montagem de componentes reativos isolados via `importmap` nativo do Rails, eliminando a complexidade de bundlers externos (Zero React).

### Comandos Essenciais de Operação

1. **Criar e Popular o Banco de Dados (Setup Inicial)**:
   ```bash
   bin/rails db:prepare db:seed
   ```
   *(Gera as tabelas no PostgreSQL via Docker e cria dados de visitantes de teste).*

2. **Subir o Servidor de Desenvolvimento**:
   ```bash
   bin/dev
   # ou alternativa tradicional:
   bin/rails s -p 3000
   ```
   Acesse o dashboard interativo em `http://localhost:3000`.
