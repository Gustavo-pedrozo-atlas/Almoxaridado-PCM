import { BaseSchema } from '@adonisjs/lucid/schema'

export default class extends BaseSchema {
  protected tableName = 'parts'

  async up() {
    this.schema.createTable(this.tableName, (table) => {
      table.uuid('id').primary().defaultTo(this.db.rawQuery('gen_random_uuid()').knexQuery)
      table.string('code').notNullable().unique()
      table.string('name').notNullable()
      table
        .uuid('category_id')
        .nullable()
        .references('id')
        .inTable('categories')
        .onDelete('SET NULL')
      table.text('description').nullable()
      table.string('unit').notNullable().defaultTo('UN')
      table.string('image_url').nullable()
      table.string('location').nullable()
      table.decimal('min_stock', 10, 2).notNullable().defaultTo(0)
      table.decimal('max_stock', 10, 2).nullable()
      table.decimal('current_stock', 10, 2).notNullable().defaultTo(0)
      table.string('manufacturer').nullable()
      table.boolean('is_active').notNullable().defaultTo(true)
      table.timestamp('created_at').notNullable()
      table.timestamp('updated_at').notNullable()
      table.timestamp('deleted_at').nullable()

      table.index('code')
      table.index('category_id')
      table.index('is_active')
      table.index('deleted_at')
      table.index('current_stock')
    })
  }

  async down() {
    this.schema.dropTable(this.tableName)
  }
}