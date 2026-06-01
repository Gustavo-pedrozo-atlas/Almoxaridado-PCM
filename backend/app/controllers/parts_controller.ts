import type { HttpContext } from '@adonisjs/core/http'
import Part from '#models/part'
import Category from '#models/category'
import { randomUUID } from 'crypto'

export default class PartsController {
  /**
   * List all parts with pagination and filters
   */
  async index({ request, response, auth }: HttpContext) {
    const page = request.input('page', 1)
    const perPage = request.input('perPage', 10)
    const search = request.input('search', '')
    const categoryId = request.input('categoryId', '')
    const stockStatus = request.input('stockStatus', '') // normal, minimum, critical
    const isActive = request.input('isActive', '')

    let query = Part.query().whereNull('deletedAt')

    if (search) {
      query.where((builder) => {
        builder.where('name', 'ilike', `%${search}%`).orWhere('code', 'ilike', `%${search}%`)
      })
    }

    if (categoryId) {
      query.where('categoryId', categoryId)
    }

    if (isActive !== '') {
      query.where('isActive', isActive === 'true')
    }

    // Filter by stock status
    if (stockStatus === 'critical') {
      query.where('currentStock', '<=', 0)
    } else if (stockStatus === 'minimum') {
      query.where((builder) => {
        builder.where('currentStock', '>', 0).andWhere('currentStock', '<=', 'minStock')
      })
    }

    const parts = await query.orderBy('name', 'asc').paginate(page, perPage)

    return response.ok({
      data: {
        parts: parts.map((part) => ({
          id: part.id,
          code: part.code,
          name: part.name,
          categoryId: part.categoryId,
          description: part.description,
          unit: part.unit,
          imageUrl: part.imageUrl,
          location: part.location,
          minStock: part.minStock,
          maxStock: part.maxStock,
          currentStock: part.currentStock,
          manufacturer: part.manufacturer,
          isActive: part.isActive,
          stockStatus: part.stockStatus,
          createdAt: part.createdAt,
        })),
        pagination: {
          currentPage: parts.getCurrentPage(),
          lastPage: parts.getLastPage(),
          perPage: parts.getPerPage(),
          total: parts.getTotal(),
        },
      },
    })
  }

  /**
   * Create a new part
   */
  async store({ request, response, auth }: HttpContext) {
    const {
      code,
      name,
      categoryId,
      description,
      unit,
      location,
      minStock,
      maxStock,
      manufacturer,
    } = request.only([
      'code',
      'name',
      'categoryId',
      'description',
      'unit',
      'location',
      'minStock',
      'maxStock',
      'manufacturer',
    ])

    // Validate required fields
    if (!code || !name || !unit) {
      return response.badRequest({
        message: 'Código, nome e unidade are obrigatórios',
      })
    }

    // Check if code already exists
    const existingPart = await Part.findBy('code', code)
    if (existingPart && !existingPart.deletedAt) {
      return response.conflict({
        message: 'Código já cadastrado',
      })
    }

    // Create part
    const part = await Part.create({
      id: randomUUID(),
      code,
      name,
      categoryId: categoryId || null,
      description: description || null,
      unit,
      location: location || null,
      minStock: minStock || 0,
      maxStock: maxStock || null,
      currentStock: 0,
      manufacturer: manufacturer || null,
      isActive: true,
    })

    // Audit log
    await Part.auditLogs.create({
      userId: auth.user!.id,
      action: 'CREATE',
      tableName: 'parts',
      recordId: part.id,
      ipAddress: request.ip(),
      userAgent: request.header('user-agent'),
      newValues: { code, name, unit },
    })

    return response.created({
      message: 'Peça cadastrada com sucesso',
      data: part.serialize(),
    })
  }

  /**
   * Show a specific part
   */
  async show({ params, response }: HttpContext) {
    const part = await Part.find(params.id)

    if (!part || part.deletedAt) {
      return response.notFound({ message: 'Peça não encontrada' })
    }

    return response.ok({ data: part.serialize() })
  }

  /**
   * Update a part
   */
  async update({ params, request, response, auth }: HttpContext) {
    const part = await Part.find(params.id)

    if (!part || part.deletedAt) {
      return response.notFound({ message: 'Peça não encontrada' })
    }

    const oldValues = part.serialize()
    const {
      name,
      categoryId,
      description,
      unit,
      location,
      minStock,
      maxStock,
      manufacturer,
    } = request.only([
      'name',
      'categoryId',
      'description',
      'unit',
      'location',
      'minStock',
      'maxStock',
      'manufacturer',
    ])

    // Update fields (code cannot be changed)
    if (name) part.name = name
    if (categoryId !== undefined) part.categoryId = categoryId
    if (description !== undefined) part.description = description
    if (unit) part.unit = unit
    if (location !== undefined) part.location = location
    if (minStock !== undefined) part.minStock = minStock
    if (maxStock !== undefined) part.maxStock = maxStock
    if (manufacturer !== undefined) part.manufacturer = manufacturer

    await part.save()

    // Audit log
    await Part.auditLogs.create({
      userId: auth.user!.id,
      action: 'UPDATE',
      tableName: 'parts',
      recordId: part.id,
      ipAddress: request.ip(),
      userAgent: request.header('user-agent'),
      oldValues,
      newValues: part.serialize(),
    })

    return response.ok({
      message: 'Peça atualizada com sucesso',
      data: part.serialize(),
    })
  }

  /**
   * Soft delete a part
   */
  async destroy({ params, response, auth }: HttpContext) {
    const part = await Part.find(params.id)

    if (!part || part.deletedAt) {
      return response.notFound({ message: 'Peça não encontrada' })
    }

    // Check if part has stock
    if (part.currentStock > 0) {
      return response.badRequest({
        message: 'Não é possível excluir peça com estoque positivo',
      })
    }

    const oldValues = part.serialize()

    // Soft delete
    part.deletedAt = new Date()
    part.isActive = false
    await part.save()

    // Audit log
    await Part.auditLogs.create({
      userId: auth.user!.id,
      action: 'DELETE',
      tableName: 'parts',
      recordId: part.id,
      ipAddress: request.ip(),
      userAgent: request.header('user-agent'),
      oldValues,
    })

    return response.ok({ message: 'Peça excluída com sucesso' })
  }

  /**
   * Get parts by category
   */
  async byCategory({ params, response }: HttpContext) {
    const parts = await Part.query()
      .where('categoryId', params.categoryId)
      .whereNull('deletedAt')
      .where('isActive', true)
      .orderBy('name', 'asc')

    return response.ok({ data: parts })
  }

  /**
   * Get stock critical parts
   */
  async criticalStock({ response }: HttpContext) {
    const parts = await Part.query()
      .whereNull('deletedAt')
      .where('isActive', true)
      .where('currentStock', '<=', 0)
      .orderBy('name', 'asc')

    return response.ok({ data: parts })
  }

  /**
   * Get minimum stock parts
   */
  async minimumStock({ response }: HttpContext) {
    const parts = await Part.query()
      .whereNull('deletedAt')
      .where('isActive', true)
      .where((builder) => {
        builder.where('currentStock', '>', 0).andWhere('currentStock', '<=', 'minStock')
      })
      .orderBy('name', 'asc')

    return response.ok({ data: parts })
  }
}