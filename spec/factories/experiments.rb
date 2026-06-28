# == Schema Information
#
# Table name: experiments
#
#  id             :bigint           not null, primary key
#  hypothesis     :text
#  name           :string           not null
#  primary_metric :string           default("conversion")
#  status         :string           default("draft"), not null
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#
FactoryBot.define do
  factory :experiment do
    sequence(:name) { |n| "Experimento #{n}" }
    hypothesis { "Se mudarmos X, a métrica Y aumenta." }
    status { "running" }
    primary_metric { "conversion" }
  end
end
