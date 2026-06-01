import { BaseSchema } from '@adonisjs/lucid/schema'

export default class extends BaseSchema {
  protected tableName = 'movement_items'

  async up() {
    this.schema.createTable(this.tableName, (table) => {
      table.uuid('id').primary().defaultTo(this.db.rawQuery('gen_random_uuid()').knexQuery)
      table
        .uuid('movement_id')
        .notNullable()
        .references('id')
        .inTable('movements')
        .onDelete('CASCADE')
      table
        .uuid('part_id')
        .notNullable()
        .references('id')
        .inTable('parts')
        .onDelete('RESTRICT')
      table.decimal('quantity', 10, 2).notNullable()
      table.decimal('unit_price', 12, 2).notNullable().defaultTo(0)
      table.decimal('total_price', 12, 2).notNullable().defaultTo(0)
      table.text('notes').nullable()
      table.timestamp('created_at').notNullable()
      table.timestamp('updated_at').notNullable()

      table.index('movement_id')
      table.index('part_id')
    })
  }

  async down() {
    this.schema.dropTable(this.tableName)
  }
}