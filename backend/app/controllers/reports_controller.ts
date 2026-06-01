import type { HttpContext } from '@adonisjs/core/http'
import Part from '#models/part'
import Movement from '#models/movement'
import User from '#models/user'
import db from '@adonisjs/lucid/services/db'

export default class ReportsController {
  /**
   * Generate stock report
   */
  async stockReport({ request, response, auth }: HttpContext) {
    // Only authorized users can access reports
    if (auth.user?.role === 'viewer' && auth.user?.role !== 'admin' && auth.user?.role !== 'user') {
      return response.forbidden({ message: 'Acesso negado' })
    }

    const { categoryId, stockStatus } = request.qs()

    let query = Part.query().whereNull('deletedAt').where('isActive', true)

    if (categoryId) {
      query.where('categoryId', categoryId)
    }

    if (stockStatus === 'critical') {
      query.where('currentStock', '<=', 0)
    } else if (stockStatus === 'minimum') {
      query.where((builder) => {
        builder.where('currentStock', '>', 0).andWhere('currentStock', '<=', 'minStock')
      })
    }

    const parts = await query.orderBy('name', 'asc').all()

    const totalParts = parts.length
    const criticalParts = parts.filter((p) => p.currentStock <= 0).length
    const minimumParts = parts.filter((p) => p.currentStock > 0 && p.currentStock <= p.minStock).length
    const normalParts = totalParts - criticalParts - minimumParts

    return response.ok({
      data: {
        summary: {
          totalParts,
          criticalParts,
          minimumParts,
          normalParts,
        },
        parts: parts.map((part) => ({
          code: part.code,
          name: part.name,
          category: part.categoryId,
          currentStock: part.currentStock,
          minStock: part.minStock,
          maxStock: part.maxStock,
          stockStatus: part.stockStatus,
          location: part.location,
        })),
      },
    })
  }

  /**
   * Generate movements report
   */
  async movementsReport({ request, response, auth }: HttpContext) {
    const { type, startDate, endDate, documentNumber } = request.qs()

    let query = Movement.query()

    if (type) {
      query.where('type', type)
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

    // Non-admin users can only see their own movements
    if (auth.user?.role !== 'admin') {
      query.where('responsibleId', auth.user!.id)
    }

    const movements = await query
      .preload('responsible')
      .orderBy('createdAt', 'desc')
      .all()

    const summary = {
      total: movements.length,
      entries: movements.filter((m) => m.type === 'ENTRADA').length,
      exits: movements.filter((m) => m.type === 'SAIDA').length,
      adjustments: movements.filter((m) => m.type.startsWith('AJUSTE')).length,
      transfers: movements.filter((m) => m.type === 'TRANSFERENCIA').length,
    }

    return response.ok({
      data: {
        summary,
        movements: movements.map((movement) => ({
          id: movement.id,
          type: movement.type,
          documentNumber: movement.documentNumber,
          nfNumber: movement.nfNumber,
          responsible: movement.responsible.name,
          status: movement.status,
          totalValue: movement.totalValue,
          createdAt: movement.createdAt,
        })),
      },
    })
  }

  /**
   * Generate consumption report
   */
  async consumptionReport({ request, response, auth }: HttpContext) {
    const { startDate, endDate, partId } = request.qs()

    // Default to last 30 days
    const defaultEnd = new Date()
    const defaultStart = new Date()
    defaultStart.setDate(defaultStart.getDate() - 30)

    const start = startDate ? new Date(startDate) : defaultStart
    const end = endDate ? new Date(endDate) : defaultEnd

    let query = Movement.query()
      .whereIn('type', ['SAIDA', 'AJUSTE_SUB'])
      .whereBetween('createdAt', [start, end])

    if (partId) {
      query.whereHas('items', (itemsQuery) => {
        itemsQuery.where('partId', partId)
      })
    }

    const movements = await query
      .preload('items', (itemsQuery) => {
        itemsQuery.preload('part')
      })
      .orderBy('createdAt', 'desc')
      .all()

    // Group by part
    const consumptionByPart = new Map<string, { part: any; totalQuantity: number; totalValue: number }>()

    for (const movement of movements) {
      for (const item of movement.items) {
        const part = item.part
        if (!consumptionByPart.has(part.id)) {
          consumptionByPart.set(part.id, {
            part: {
              code: part.code,
              name: part.name,
              unit: part.unit,
            },
            totalQuantity: 0,
            totalValue: 0,
          })
        }
        const data = consumptionByPart.get(part.id)!
        data.totalQuantity += item.quantity
        data.totalValue += item.totalPrice
      }
    }

    return response.ok({
      data: {
        period: {
          start: start.toISOString(),
          end: end.toISOString(),
        },
        summary: {
          totalItems: consumptionByPart.size,
          totalQuantity: Array.from(consumptionByPart.values()).reduce((sum, item) => sum + item.totalQuantity, 0),
          totalValue: Array.from(consumptionByPart.values()).reduce((sum, item) => sum + item.totalValue, 0),
        },
        consumption: Array.from(consumptionByPart.values())
          .sort((a, b) => b.totalValue - a.totalValue)
          .map((item) => ({
            part: item.part,
            totalQuantity: item.totalQuantity,
            totalValue: item.totalValue,
          })),
      },
    })
  }

  /**
   * Generate audit report
   */
  async auditReport({ request, response, auth }: HttpContext) {
    // Only admin can access audit logs
    if (auth.user?.role !== 'admin') {
      return response.forbidden({ message: 'Acesso negado' })
    }

    const { startDate, endDate, action, tableName, userId } = request.qs()

    let query = User.auditLogs.query()

    if (startDate && endDate) {
      query.whereBetween('createdAt', [startDate, endDate])
    } else if (startDate) {
      query.where('createdAt', '>=', startDate)
    } else if (endDate) {
      query.where('createdAt', '<=', endDate)
    }

    if (action) {
      query.where('action', action)
    }

    if (tableName) {
      query.where('tableName', tableName)
    }

    if (userId) {
      query.where('userId', userId)
    }

    const logs = await query
      .preload('user')
      .orderBy('createdAt', 'desc')
      .limit(100)
      .all()

    return response.ok({
      data: {
        logs: logs.map((log) => ({
          id: log.id,
          userId: log.userId,
          user: log.user ? { name: log.user.name, email: log.user.email } : null,
          action: log.action,
          tableName: log.tableName,
          recordId: log.recordId,
          ipAddress: log.ipAddress,
          createdAt: log.createdAt,
        })),
      },
    })
  }

  /**
   * Generate dashboard report
   */
  async dashboardReport({ response, auth }: HttpContext) {
    // Get current stock value
    const stockValue = await Part.query()
      .whereNull('deletedAt')
      .where('isActive', true)
      .sum('currentStock as total')
      .first()

    // Get parts count by status
    const totalParts = await Part.query()
      .whereNull('deletedAt')
      .where('isActive', true)
      .count('* as total')
      .first()

    const criticalParts = await Part.query()
      .whereNull('deletedAt')
      .where('isActive', true)
      .where('currentStock', '<=', 0)
      .count('* as total')
      .first()

    const minimumParts = await Part.query()
      .whereNull('deletedAt')
      .where('isActive', true)
      .where((builder) => {
        builder.where('currentStock', '>', 0).andWhere('currentStock', '<=', 'minStock')
      })
      .count('* as total')
      .first()

    // Get movements count
    const today = new Date()
    today.setHours(0, 0, 0, 0)

    const movementsToday = await Movement.query()
      .where('createdAt', '>=', today)
      .count('* as total')
      .first()

    const movementsMonth = await Movement.query()
      .whereMonth('createdAt', today.getMonth() + 1)
      .whereYear('createdAt', today.getFullYear())
      .count('* as total')
      .first()

    // Get pending approvals
    const pendingApprovals = await Movement.query()
      .where('status', 'pending')
      .count('* as total')
      .first()

    // Get active users
    const activeUsers = await User.query()
      .whereNull('deletedAt')
      .where('isActive', true)
      .count('* as total')
      .first()

    return response.ok({
      data: {
        stock: {
          totalParts: totalParts?.$extras.total || 0,
          criticalParts: criticalParts?.$extras.total || 0,
          minimumParts: minimumParts?.$extras.total || 0,
          normalParts:
            (totalParts?.$extras.total || 0) -
            (criticalParts?.$extras.total || 0) -
            (minimumParts?.$extras.total || 0),
        },
        movements: {
          today: movementsToday?.$extras.total || 0,
          thisMonth: movementsMonth?.$extras.total || 0,
        },
        approvals: {
          pending: pendingApprovals?.$extras.total || 0,
        },
        users: {
          active: activeUsers?.$extras.total || 0,
        },
      },
    })
  }

  /**
   * Export report to CSV
   */
  async exportCSV({ request, response, auth }: HttpContext) {
    const { type } = request.qs()

    let data: any[] = []
    let filename = 'report.csv'

    if (type === 'stock') {
      const result = await this.stockReport({ request, response, auth } as HttpContext)
      data = result.response._data.data.parts
      filename = 'stock_report.csv'
    } else if (type === 'movements') {
      const result = await this.movementsReport({ request, response, auth } as HttpContext)
      data = result.response._data.data.movements
      filename = 'movements_report.csv'
    }

    // Generate CSV
    if (data.length === 0) {
      return response.ok({ message: 'No data to export' })
    }

    const headers = Object.keys(data[0])
    const csvContent = [
      headers.join(','),
      ...data.map((row) => headers.map((header) => `"${row[header] || ''}"`).join(',')),
    ].join('\n')

    response.header('Content-Type', 'text/csv')
    response.header('Content-Disposition', `attachment; filename="${filename}"`)

    return response.ok(csvContent)
  }
}