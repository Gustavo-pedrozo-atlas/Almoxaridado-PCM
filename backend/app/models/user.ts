import { DateTime } from 'luxon'
import Hash from '@adonisjs/core/services/hash'
import { compose } from '@poppinss/utils'
import { withAuthFinder } from '@adonisjs/auth/mixins/lucid'
import { BaseModel, column, beforeSave, beforeUpdate } from '@adonisjs/lucid/orm'

export type UserRole = 'admin' | 'user' | 'viewer'

export class User extends compose(BaseModel, withAuthFinder(() => Hash, { uids: ['email'], passwordColumnName: 'password' })) {
  @column({ isPrimary: true })
  declare id: string

  @column()
  declare name: string

  @column()
  declare email: string

  @column({ serializeAs: null })
  declare password: string

  @column()
  declare role: UserRole

  @column()
  declare isActive: boolean

  @column()
  declare avatarUrl: string | null

  @column()
  declare phone: string | null

  @column()
  declare department: string | null

  @column()
  declare failedAttempts: number

  @column()
  declare lockedUntil: DateTime | null

  @column.dateTime({ autoCreate: true })
  declare createdAt: DateTime

  @column.dateTime({ autoCreate: true, autoUpdate: true })
  declare updatedAt: DateTime | null

  @column.dateTime()
  declare deletedAt: DateTime | null

  @beforeSave()
  static async hashPassword(user: User) {
    if (user.$dirty.password) {
      user.password = await Hash.make(user.password)
    }
  }

  @beforeUpdate()
  static resetFailedAttempts(user: User) {
    if (user.$dirty.password) {
      user.failedAttempts = 0
      user.lockedUntil = null
    }
  }
}

export default User