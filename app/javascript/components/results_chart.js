// Componente Vue (ilha) — gráfico de barras das taxas de conversão.
// Usa template string (o build vue.esm-browser inclui o compilador) e classes
// Tailwind no markup. Sem libs externas de chart: as barras são divs proporcionais.
export default {
  props: {
    stats: { type: Object, required: true }
  },
  computed: {
    arms() {
      const s = this.stats
      const max = Math.max(s.control.rate, s.treatment.rate, 0.0001)
      return [
        { label: "control",   ...s.control,   pct: (s.control.rate / max) * 100,   color: "bg-gray-400" },
        { label: "treatment", ...s.treatment, pct: (s.treatment.rate / max) * 100, color: "bg-indigo-500" }
      ]
    },
    liftLabel() {
      return (this.stats.lift * 100).toFixed(1) + "%"
    },
    verdict() {
      if (this.stats.total_exposures === 0) return { text: "Sem dados", cls: "text-gray-400" }
      if (this.stats.significant)            return { text: "Significativo ✅", cls: "text-green-600" }
      return { text: "Inconclusivo ⏳", cls: "text-amber-600" }
    }
  },
  template: `
    <div>
      <div class="space-y-3">
        <div v-for="arm in arms" :key="arm.label">
          <div class="flex justify-between text-sm mb-1">
            <span class="font-medium capitalize">{{ arm.label }}</span>
            <span class="text-gray-500">{{ (arm.rate * 100).toFixed(2) }}% ({{ arm.conversions }}/{{ arm.exposures }})</span>
          </div>
          <div class="h-3 bg-gray-100 rounded-full overflow-hidden">
            <div :class="arm.color" class="h-full rounded-full transition-all duration-500"
                 :style="{ width: arm.pct + '%' }"></div>
          </div>
        </div>
      </div>
      <div class="flex items-center justify-between mt-4 pt-3 border-t border-gray-100 text-sm">
        <span>Lift: <strong>{{ liftLabel }}</strong></span>
        <span :class="verdict.cls" class="font-semibold">{{ verdict.text }}</span>
      </div>
    </div>
  `
}
