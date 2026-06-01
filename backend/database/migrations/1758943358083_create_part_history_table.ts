import { BaseSchema } from '@adonisjs/lucid/schema'

export default class extends BaseSchema {
  protected tableName = 'part_history'

  async up() {
    this.schema.createTable(this.tableName, (table) => {
      table.uuid('id').primary().defaultTo(this.db.rawQuery('gen_random_uuid()').knexQuery)
      table
        .uuid('part_id')
        .notNullable()
        .references('id')
        .inTable('parts')
        .onDelete('CASCADE')
      table
        .uuid('movement_id')
        .nullable()
        .references('id')
        .inTable('movements')
        .onDelete('SET NULL')
      table.decimal('old_stock', 10, 2).notNullable()
      table.decimal('new_stock', 10, 2).notNullable()
      table.string('change_type').notNullable()
      table.text('notes').nullable()
      table.timestamp('created_at').notNullable()

      table.index('part_id')
      table.index('movement_id')
      table.index('created_at')
    })
  }

  async down() {
    this.schema.dropTable(this.tableName)
  }
}