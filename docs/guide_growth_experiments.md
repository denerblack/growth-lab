# Definitive Guide to Growth Hacking & Experiments (Rails 8)

This practical and statistical guide is structured as a complete reference for experimentation architecture and interview preparation for Senior Product Engineer (Growth Team) roles.

---

## 1. Statistical Glossary & Exact Formulas

To validate A/B experiments with deterministic mathematical rigor, we use the following core metrics and calculations:

* **Exposures (N)**: Total unique visitors exposed to a specific variant.
* **Conversions (C)**: Total unique visitors who successfully performed the desired target action.
* **Conversion Rate (CR)**: The success ratio of the sample group.
  $$\text{CR} = \frac{C}{N}$$
* **Lift (Relative Gain)**: The relative percentage improvement of Variant (B) over Control (A).
  $$\text{Lift} = \left( \frac{\text{CR}_B - \text{CR}_A}{\text{CR}_A} \right) \times 100$$
* **Standard Error (SE)**: Measures the precision and sampling uncertainty of the conversion rate.
  $$\text{SE} = \sqrt{\frac{\text{CR} \times (1 - \text{CR})}{N}}$$
* **Z-Score ($z$)**: The number of standard deviations separating the performance of the control and experimental groups.
  $$z = \frac{\text{CR}_B - \text{CR}_A}{\sqrt{\text{SE}_A^2 + \text{SE}_B^2}}$$
* **Z-Test**: A statistical hypothesis test assuming a normal distribution used to compare the conversion rates of two independent samples and verify whether the observed difference is real or random noise.
* **P-Value ($p$)**: The probability of obtaining the observed results assuming the Null Hypothesis (no real difference) is true.
  * **Golden Rule**: $p < 0.05$ indicates statistical significance ($\ge 95\%$).
* **95% Confidence Interval (95% CI)**: The estimated range of values where the true experimental gain likely falls.
  $$\text{CI} = (\text{CR}_B - \text{CR}_A) \pm 1.96 \times \sqrt{\text{SE}_A^2 + \text{SE}_B^2}$$
  * **Zero-Crossing Rule**: If the confidence interval crosses $0$ (e.g., $-1.2\%$ to $+3.4\%$), the test is **inconclusive / statistical tie**, as there is a mathematical probability that the true impact is zero or negative.
* **SRM (Sample Ratio Mismatch)**: A statistical check (via Chi-Square) to verify if traffic was split in the expected proportions (e.g., 50/50). Mismatches indicate tracking bugs or assignment bias.
* **Sample Size**: Pre-calculating the required traffic volume to achieve adequate statistical power (typically $80\%$) before launching an experiment.
* **Guardrail Metrics**: Critical business metrics (e.g., page load latency, unsubscribe rate, error rates) monitored to ensure a winning growth variant does not negatively impact core system health.

---

## 2. Growth Lab Project Architecture (Rails 8)

The `growth_lab` application implements a modern full-stack experimentation engine:

* **Deterministic Assignment (Sticky)**: Visitor assignment calculated via `SHA256` hashing of user/session IDs, guaranteeing consistent variant delivery without heavy database lookups.
* **Hotwire (Turbo + Stimulus)**: Real-time UI updates. The `Content missing` log notice is standard Turbo behavior when requesting dynamic frames on a freshly initialized, empty database.
* **Vue.js Island**: Reactive UI components mounted via native Rails `importmap`, eliminating Node bundler overhead (Zero React).

### Essential Operational Commands

1. **Database Setup & Seed**:
   ```bash
   bin/rails db:prepare db:seed
   ```
   *(Initializes PostgreSQL tables via Docker and populates initial sample visitors).*

2. **Start Development Server**:
   ```bash
   bin/dev
   # or traditional server:
   bin/rails s -p 3000
   ```
   Access the interactive analytics dashboard at `http://localhost:3000`.
