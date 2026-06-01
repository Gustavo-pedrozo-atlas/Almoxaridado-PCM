import { DateTime } from 'luxon'
import { BaseModel, column, belongsTo } from '@adonisjs/lucid/orm'
import type { BelongsTo } from '@adonisjs/lucid/types/relations'
import { Movement } from './movement.ts'
import { Part } from './part.ts'

export class MovementItem extends BaseModel {
  @column({ isPrimary: true })
  declare id: string

  @column()
  declare movementId: string

  @column()
  declare partId: string

  @column()
  declare quantity: number

  @column()
  declare unitPrice: number

  @column()
  declare totalPrice: number

  @column()
  declare notes: string | null

  @column.dateTime({ autoCreate: true })
  declare createdAt: DateTime

  @column.dateTime({ autoCreate: true, autoUpdate: true })
  declare updatedAt: DateTime | null

  @belongsTo(() => Movement)
  declare movement: BelongsTo<typeof Movement>

  @belongsTo(() => Part)
  declare part: BelongsTo<typeof Part>
}