// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"
import { createApp } from "vue"
import ResultsChart from "components/results_chart"

// Monta a ILHA Vue no #results-chart. Usamos turbo:load (não DOMContentLoaded):
// com Turbo Drive a página não recarrega de verdade, então este é o evento certo.
function mountResultsChart() {
  const el = document.getElementById("results-chart")
  if (!el || el.dataset.mounted) return
  el.dataset.mounted = "true"
  const stats = JSON.parse(el.dataset.stats)
  createApp(ResultsChart, { stats }).mount(el)
}

document.addEventListener("turbo:load", mountResultsChart)
