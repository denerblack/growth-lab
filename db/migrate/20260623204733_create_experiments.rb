class CreateExperiments < ActiveRecord::Migration[8.1]
  def change
    create_table :experiments do |t|
      t.string :name, null: false
      t.text :hypothesis
      t.string :status, null: false, default: "draft" # draft | running | stopped
      t.string :primary_metric, default: "conversion"

      t.timestamps
    end
  end
end
