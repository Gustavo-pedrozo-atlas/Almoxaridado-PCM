import { DateTime } from 'luxon'
import { BaseModel, column, belongsTo } from '@adonisjs/lucid/orm'
import type { BelongsTo } from '@adonisjs/lucid/types/relations'
import { Movement } from './movement.ts'
import { User } from './user.ts'

export type ApprovalStatus = 'approved' | 'rejected' | 'pending'

export class Approval extends BaseModel {
  @column({ isPrimary: true })
  declare id: string

  @column()
  declare movementId: string

  @column()
  declare approverId: string

  @column()
  declare status: ApprovalStatus

  @column()
  declare comments: string | null

  @column()
  declare approvedAt: DateTime | null

  @column.dateTime({ autoCreate: true })
  declare createdAt: DateTime

  @column.dateTime({ autoCreate: true, autoUpdate: true })
  declare updatedAt: DateTime | null

  @belongsTo(() => Movement)
  declare movement: BelongsTo<typeof Movement>

  @belongsTo(() => User)
  declare approver: BelongsTo<typeof User>
}