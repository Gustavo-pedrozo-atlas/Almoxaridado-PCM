import { BaseSchema } from '@adonisjs/lucid/schema'

export default class extends BaseSchema {
  protected tableName = 'movements'

  async up() {
    this.schema.createTable(this.tableName, (table) => {
      table.uuid('id').primary().defaultTo(this.db.rawQuery('gen_random_uuid()').knexQuery)
      table
        .enu('type', [
          'ENTRADA',
          'SAIDA',
          'AJUSTE_ADD',
          'AJUSTE_SUB',
          'TRANSFERENCIA',
          'ESTORNO',
        ])
        .notNullable()
      table.string('document_number').nullable()
      table.string('nf_number').nullable()
      table.string('os_number').nullable()
      table.string('supplier').nullable()
      table.string('cost_center').nullable()
      table.string('destination').nullable()
      table
        .uuid('responsible_id')
        .notNullable()
        .references('id')
        .inTable('users')
        .onDelete('RESTRICT')
      table
        .enu('status', ['pending', 'approved', 'completed', 'cancelled'])
        .notNullable()
        .defaultTo('pending')
      table.decimal('total_value', 12, 2).notNullable().defaultTo(0)
      table.text('notes').nullable()
      table.jsonb('metadata').nullable()
      table.timestamp('created_at').notNullable()
      table.timestamp('updated_at').notNullable()

      table.index('type')
      table.index('responsible_id')
      table.index('status')
      table.index('created_at')
    })
  }

  async down() {
    this.schema.dropTable(this.tableName)
  }
}