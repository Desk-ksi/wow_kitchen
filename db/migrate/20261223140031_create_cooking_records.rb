class CreateCookingRecords < ActiveRecord::Migration[8.1]
  def change
    create_table :cooking_records do |t|
      t.references :user, null: false, foreign_key: true
      t.integer :recipe_id, null: false
      t.string :recipe_title, null: false
      t.string :recipe_image
      t.integer :score, null: false
      t.timestamps
    end
  end
end
