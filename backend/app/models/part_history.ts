import { DateTime } from 'luxon'
import { BaseModel, column, belongsTo } from '@adonisjs/lucid/orm'
import type { BelongsTo } from '@adonisjs/lucid/types/relations'
import { Part } from '#models/part'
import { Movement } from '#models/movement'

export class PartHistory extends BaseModel {
  @column({ isPrimary: true })
  declare id: string

  @column()
  declare partId: string

  @column()
  declare movementId: string | null

  @column()
  declare oldStock: number

  @column()
  declare newStock: number

  @column()
  declare changeType: string

  @column()
  declare notes: string | null

  @column.dateTime({ autoCreate: true })
  declare createdAt: DateTime

  @belongsTo(() => Part)
  declare part: BelongsTo<typeof Part>

  @belongsTo(() => Movement)
  declare movement: BelongsTo<typeof Movement>
}