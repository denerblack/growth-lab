class CreateEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :events do |t|
      t.references :experiment, null: false, foreign_key: true
      t.string :visitor_id, null: false
      t.string :variant, null: false           # control | treatment
      t.string :kind, null: false              # exposure | conversion

      t.timestamps
    end

    # Acelera a agregação do dashboard (group by variant/kind) — performance importa em growth.
    add_index :events, [:experiment_id, :variant, :kind]
    # Garante 1 exposure por visitante/experimento (idempotência da exposição).
    add_index :events, [:experiment_id, :visitor_id, :kind], unique: true,
              name: "index_events_unique_visitor_kind"
  end
end
