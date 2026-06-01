import { DateTime } from 'luxon'
import { BaseModel, column, hasMany } from '@adonisjs/lucid/orm'
import type { HasMany } from '@adonisjs/lucid/types/relations'
import { MovementItem } from './movement_item.ts'
import { PartHistory } from './part_history.ts'

export class Part extends BaseModel {
  @column({ isPrimary: true })
  declare id: string

  @column()
  declare code: string

  @column()
  declare name: string

  @column()
  declare categoryId: string | null

  @column()
  declare description: string | null

  @column()
  declare unit: string

  @column()
  declare imageUrl: string | null

  @column()
  declare location: string | null

  @column()
  declare minStock: number

  @column()
  declare maxStock: number | null

  @column()
  declare currentStock: number

  @column()
  declare manufacturer: string | null

  @column()
  declare isActive: boolean

  @column.dateTime({ autoCreate: true })
  declare createdAt: DateTime

  @column.dateTime({ autoCreate: true, autoUpdate: true })
  declare updatedAt: DateTime | null

  @column.dateTime()
  declare deletedAt: DateTime | null

  // Relationships
  @hasMany(() => MovementItem)
  declare movementItems: HasMany<typeof MovementItem>

  @hasMany(() => PartHistory)
  declare partHistory: HasMany<typeof PartHistory>

  // Computed properties
  get isStockCritical(): boolean {
    return this.currentStock <= 0
  }

  get isStockMinimum(): boolean {
    return this.currentStock > 0 && this.currentStock <= this.minStock
  }

  get stockStatus(): 'normal' | 'minimum' | 'critical' {
    if (this.isStockCritical) return 'critical'
    if (this.isStockMinimum) return 'minimum'
    return 'normal'
  }
}