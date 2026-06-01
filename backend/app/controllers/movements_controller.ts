import type { HttpContext } from '@adonisjs/core/http'
import Movement from '#models/movement'
import MovementItem from '#models/movement_item'
import Part from '#models/part'
import PartHistory from '#models/part_history'
import Approval from '#models/approval'
import { randomUUID } from 'crypto'
import db from '@adonisjs/lucid/services/db'

export default class MovementsController {
  /**
   * List all movements with pagination and filters
   */
  async index({ request, response, auth }: HttpContext) {
    const page = request.input('page', 1)
    const perPage = request.input('perPage', 10)
    const type = request.input('type', '')
    const status = request.input('status', '')
    const startDate = request.input('startDate', '')
    const endDate = request.input('endDate', '')
    const documentNumber = request.input('documentNumber', '')

    let query = Movement.query()

    if (type) {
      query.where('type', type)
    }

    if (status) {
      query.where('status', status)
    }

    if (documentNumber) {
      query.where('documentNumber', 'ilike', `%${documentNumber}%`)
    }

    if (startDate && endDate) {
      query.whereBetween('createdAt', [startDate, endDate])
    } else if (startDate) {
      query.where('createdAt', '>=', startDate)
    } else if (endDate) {
      query.where('createdAt', '<=', endDate)
    }

    // Only non-admin users can only see their own movements
    if (auth.user?.role !== 'admin') {
      query.where('responsibleId', auth.user!.id)
    }

    const movements = await query
      .preload('responsible')
      .preload('items', (itemsQuery) => {
        itemsQuery.preload('part')
      })
      .orderBy('createdAt', 'desc')
      .paginate(page, perPage)

    return response.ok({
      data: {
        movements: movements.map((movement) => ({
          id: movement.id,
          type: movement.type,
          documentNumber: movement.documentNumber,
          nfNumber: movement.nfNumber,
          osNumber: movement.osNumber,
          supplier: movement.supplier,
          costCenter: movement.costCenter,
          destination: movement.destination,
          responsibleId: movement.responsibleId,
          responsible: movement.responsible,
          status: movement.status,
          totalValue: movement.totalValue,
          notes: movement.notes,
          items: movement.items,
          createdAt: movement.createdAt,
        })),
        pagination: {
          currentPage: movements.getCurrentPage(),
          lastPage: movements.getLastPage(),
          perPage: movements.getPerPage(),
          total: movements.getTotal(),
        },
      },
    })
  }

  /**
   * Create a new movement
   */
  async store({ request, response, auth }: HttpContext) {
    const {
      type,
      documentNumber,
      nfNumber,
      osNumber,
      supplier,
      costCenter,
      destination,
      notes,
      items,
    } = request.only([
      'type',
      'documentNumber',
      'nfNumber',
      'osNumber',
      'supplier',
      'costCenter',
      'destination',
      'notes',
      'items',
    ])

    // Validate required fields
    if (!type || !items || items.length === 0) {
      return response.badRequest({
        message: 'Tipo e itens são obrigatórios',
      })
    }

    // Validate movement type
    const validTypes = ['ENTRADA', 'SAIDA', 'AJUSTE_ADD', 'AJUSTE_SUB', 'TRANSFERENCIA']
    if (!validTypes.includes(type)) {
      return response.badRequest({
        message: 'Tipo de movimentação inválido',
      })
    }

    // Start transaction
    const trx = await db.transaction()

    try {
      // Calculate total value
      let totalValue = 0
      for (const item of items) {
        totalValue += item.quantity * (item.unitPrice || 0)
      }

      // Create movement
      const movement = await Movement.create(
        {
          id: randomUUID(),
          type,
          documentNumber: documentNumber || null,
          nfNumber: nfNumber || null,
          osNumber: osNumber || null,
          supplier: supplier || null,
          costCenter: costCenter || null,
          destination: destination || null,
          responsibleId: auth.user!.id,
          status: 'pending',
          totalValue,
          notes: notes || null,
        },
        { client: trx }
      )

      // Process items
      for (const item of items) {
        const part = await Part.find(item.partId)
        if (!part || part.deletedAt) {
          throw new Error(`Peça ${item.partId} não encontrada`)
        }

        if (!part.isActive) {
          throw new Error(`Peça ${part.name} está inativa`)
        }

        // Validate stock for exit movements
        if (['SAIDA', 'AJUSTE_SUB'].includes(type)) {
          if (part.currentStock < item.quantity) {
            throw new Error(`Estoque insuficiente para ${part.name}`)
          }
        }

        // Create movement item
        await MovementItem.create(
          {
            id: randomUUID(),
            movementId: movement.id,
            partId: part.id,
            quantity: item.quantity,
            unitPrice: item.unitPrice || 0,
            totalPrice: item.quantity * (item.unitPrice || 0),
            notes: item.notes || null,
          },
          { client: trx }
        )

        // Update part stock
        const oldStock = part.currentStock
        if (['ENTRADA', 'AJUSTE_ADD'].includes(type)) {
          part.currentStock += item.quantity
        } else if (['SAIDA', 'AJUSTE_SUB'].includes(type)) {
          part.currentStock -= item.quantity
        }
        await part.save({ client: trx })

        // Create part history
        await PartHistory.create(
          {
            id: randomUUID(),
            partId: part.id,
            movementId: movement.id,
            oldStock,
            newStock: part.currentStock,
            changeType: type,
            notes: notes || null,
          },
          { client: trx }
        )
      }

      // Auto-approve if not requires approval
      if (!movement.requiresApproval) {
        movement.status = 'completed'
        await movement.save({ client: trx })
      }

      await trx.commit()

      // Audit log
      await Movement.auditLogs.create({
        userId: auth.user!.id,
        action: 'CREATE',
        tableName: 'movements',
        recordId: movement.id,
        ipAddress: request.ip(),
        userAgent: request.header('user-agent'),
        newValues: { type, documentNumber, totalValue },
      })

      return response.created({
        message: 'Movimentação registrada com sucesso',
        data: movement.serialize(),
      })
    } catch (error) {
      await trx.rollback()
      return response.badRequest({
        message: error.message || 'Erro ao registrar movimentação',
      })
    }
  }

  /**
   * Show a specific movement
   */
  async show({ params, response }: HttpContext) {
    const movement = await Movement.find(params.id)

    if (!movement) {
      return response.notFound({ message: 'Movimentação não encontrada' })
    }

    await movement.load('responsible')
    await movement.load('items', (itemsQuery) => {
      itemsQuery.preload('part')
    })
    await movement.load('approvals', (approvalsQuery) => {
      approvalsQuery.preload('approver')
    })

    return response.ok({ data: movement.serialize() })
  }

  /**
   * Approve a movement
   */
  async approve({ params, request, response, auth }: HttpContext) {
    const movement = await Movement.find(params.id)

    if (!movement) {
      return response.notFound({ message: 'Movimentação não encontrada' })
    }

    if (movement.status !== 'pending') {
      return response.badRequest({ message: 'Movimentação não está pendente' })
    }

    if (!movement.requiresApproval) {
      return response.badRequest({ message: 'Movimentação não requer aprovação' })
    }

    // Only admin can approve
    if (auth.user?.role !== 'admin') {
      return response.forbidden({ message: 'Apenas administradores podem aprovar movimentações' })
    }

    const { comments, approved } = request.only(['comments', 'approved'])

    const approval = await Approval.create({
      id: randomUUID(),
      movementId: movement.id,
      approverId: auth.user!.id,
      status: approved ? 'approved' : 'rejected',
      comments: comments || null,
      approvedAt: approved ? new Date() : null,
    })

    movement.status = approved ? 'completed' : 'cancelled'
    await movement.save()

    // Audit log
    await Movement.auditLogs.create({
      userId: auth.user!.id,
      action: approved ? 'APPROVE' : 'REJECT',
      tableName: 'movements',
      recordId: movement.id,
      ipAddress: request.ip(),
      userAgent: request.header('user-agent'),
      newValues: { status: movement.status },
    })

    return response.ok({
      message: approved ? 'Movimentação aprovada' : 'Movimentação rejeitada',
      data: { movement: movement.serialize(), approval: approval.serialize() },
    })
  }

  /**
   * Cancel a movement
   */
  async cancel({ params, response, auth }: HttpContext) {
    const movement = await Movement.find(params.id)

    if (!movement) {
      return response.notFound({ message: 'Movimentação não encontrada' })
    }

    if (movement.status !== 'pending') {
      return response.badRequest({ message: 'Apenas movimentações pendentes podem ser canceladas' })
    }

    // Only responsible or admin can cancel
    if (movement.responsibleId !== auth.user!.id && auth.user?.role !== 'admin') {
      return response.forbidden({ message: 'Acesso negado' })
    }

    movement.status = 'cancelled'
    await movement.save()

    // Audit log
    await Movement.auditLogs.create({
      userId: auth.user!.id,
      action: 'CANCEL',
      tableName: 'movements',
      recordId: movement.id,
      ipAddress: request.ip(),
      userAgent: request.header('user-agent'),
      newValues: { status: movement.status },
    })

    return response.ok({ message: 'Movimentação cancelada' })
  }

  /**
   * Get dashboard statistics
   */
  async dashboard({ response }: HttpContext) {
    const today = new Date()
    today.setHours(0, 0, 0, 0)

    const movementsToday = await Movement.query()
      .where('createdAt', '>=', today)
      .count('* as total')
      .first()

    const movementsThisMonth = await Movement.query()
      .whereMonth('createdAt', today.getMonth() + 1)
      .whereYear('createdAt', today.getFullYear())
      .count('* as total')
      .first()

    const entries = await Movement.query()
      .where('type', 'ENTRADA')
      .whereMonth('createdAt', today.getMonth() + 1)
      .sum('totalValue as total')
      .first()

    const exits = await Movement.query()
      .where('type', 'SAIDA')
      .whereMonth('createdAt', today.getMonth() + 1)
      .sum('totalValue as total')
      .first()

    const pendingApprovals = await Movement.query()
      .where('status', 'pending')
      .count('* as total')
      .first()

    return response.ok({
      data: {
        movementsToday: movementsToday?.$extras.total || 0,
        movementsThisMonth: movementsThisMonth?.$extras.total || 0,
        totalEntries: entries?.$extras.total || 0,
        totalExits: exits?.$extras.total || 0,
        pendingApprovals: pendingApprovals?.$extras.total || 0,
      },
    })
  }
}