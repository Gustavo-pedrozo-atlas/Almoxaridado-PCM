import { DateTime } from 'luxon'
import { BaseModel, column, hasMany, belongsTo } from '@adonisjs/lucid/orm'
import type { HasMany, BelongsTo } from '@adonisjs/lucid/types/relations'
import { User } from './user.ts'
import { MovementItem } from './movement_item.ts'
import { Approval } from './approval.ts'

export type MovementType =
  | 'ENTRADA'
  | 'SAIDA'
  | 'AJUSTE_ADD'
  | 'AJUSTE_SUB'
  | 'TRANSFERENCIA'
  | 'ESTORNO'

export type MovementStatus = 'pending' | 'approved' | 'completed' | 'cancelled'

export class Movement extends BaseModel {
  @column({ isPrimary: true })
  declare id: string

  @column()
  declare type: MovementType

  @column()
  declare documentNumber: string | null

  @column()
  declare nfNumber: string | null

  @column()
  declare osNumber: string | null

  @column()
  declare supplier: string | null

  @column()
  declare costCenter: string | null

  @column()
  declare destination: string | null

  @column()
  declare responsibleId: string

  @column()
  declare status: MovementStatus

  @column()
  declare totalValue: number

  @column()
  declare notes: string | null

  @column()
  declare metadata: Record<string, any> | null

  @column.dateTime({ autoCreate: true })
  declare createdAt: DateTime

  @column.dateTime({ autoCreate: true, autoUpdate: true })
  declare updatedAt: DateTime | null

  @belongsTo(() => User)
  declare responsible: BelongsTo<typeof User>

  @hasMany(() => MovementItem)
  declare items: HasMany<typeof MovementItem>

  @hasMany(() => Approval)
  declare approvals: HasMany<typeof Approval>

  get isEntry(): boolean {
    return ['ENTRADA', 'AJUSTE_ADD'].includes(this.type)
  }

  get isExit(): boolean {
    return ['SAIDA', 'AJUSTE_SUB'].includes(this.type)
  }

  get requiresApproval(): boolean {
    return ['AJUSTE_ADD', 'AJUSTE_SUB', 'TRANSFERENCIA'].includes(this.type)
  }
}