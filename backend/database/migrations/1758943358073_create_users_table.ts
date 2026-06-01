import { BaseSchema } from '@adonisjs/lucid/schema'

export default class extends BaseSchema {
  protected tableName = 'users'

  async up() {
    this.schema.createTable(this.tableName, (table) => {
      table.uuid('id').primary().defaultTo(this.db.rawQuery('gen_random_uuid()').knexQuery)
      table.string('name').notNullable()
      table.string('email', 254).notNullable().unique()
      table.string('password').notNullable()
      table.enu('role', ['admin', 'user', 'viewer']).notNullable().defaultTo('user')
      table.boolean('is_active').notNullable().defaultTo(true)
      table.string('avatar_url').nullable()
      table.string('phone').nullable()
      table.string('department').nullable()
      table.integer('failed_attempts').notNullable().defaultTo(0)
      table.timestamp('locked_until').nullable()
      table.timestamp('created_at').notNullable()
      table.timestamp('updated_at').notNullable()
      table.timestamp('deleted_at').nullable()

      // Indexes for performance
      table.index('email')
      table.index('role')
      table.index('is_active')
      table.index('deleted_at')
    })
  }

  async down() {
    this.schema.dropTable(this.tableName)
  }
}