# Pin npm packages by running ./bin/importmap

pin "application"
pin "@hotwired/turbo-rails", to: "turbo.min.js"
pin "@hotwired/stimulus", to: "stimulus.min.js"
pin "@hotwired/stimulus-loading", to: "stimulus-loading.js"
pin_all_from "app/javascript/controllers", under: "controllers"
# Vue (build ESM) — usado como "ilha" interativa no dashboard de resultados.
pin "vue", to: "vue.js"
pin_all_from "app/javascript/components", under: "components"
