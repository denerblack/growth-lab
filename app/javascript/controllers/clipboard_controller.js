import { Controller } from "@hotwired/stimulus"

// Stimulus: copia um texto (a URL da landing) pro clipboard e dá feedback visual.
// Anatomia demonstrada: values (o texto), targets (o botão), actions (click).
export default class extends Controller {
  static values = { text: String }
  static targets = ["button"]

  copy() {
    navigator.clipboard.writeText(this.textValue).then(() => {
      const original = this.buttonTarget.textContent
      this.buttonTarget.textContent = "Copiado! ✓"
      // setTimeout limpo é o tipo de coisa que o disconnect() cuidaria se persistisse.
      setTimeout(() => { this.buttonTarget.textContent = original }, 1500)
    })
  }
}
