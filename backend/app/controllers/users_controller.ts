import type { HttpContext } from '@adonisjs/core/http'
import User from '#models/user'
import { randomUUID } from 'crypto'
import Hash from '@adonisjs/hash/services/main'

export default class UsersController {
  /**
   * List all users with pagination
   */
  async index({ request, response, auth }: HttpContext) {
    const page = request.input('page', 1)
    const perPage = request.input('perPage', 10)
    const search = request.input('search', '')
    const role = request.input('role', '')
    const isActive = request.input('isActive', '')

    // Check permissions - only admin can list all users
    if (auth.user?.role !== 'admin') {
      return response.forbidden({ message: 'Acesso negado' })
    }

    let query = User.query().whereNull('deletedAt')

    if (search) {
      query.where((builder) => {
        builder.where('name', 'ilike', `%${search}%`).orWhere('email', 'ilike', `%${search}%`)
      })
    }

    if (role) {
      query.where('role', role)
    }

    if (isActive !== '') {
      query.where('isActive', isActive === 'true')
    }

    const users = await query.orderBy('createdAt', 'desc').paginate(page, perPage)

    return response.ok({
      data: {
        users: users.map((user) => ({
          id: user.id,
          name: user.name,
          email: user.email,
          role: user.role,
          isActive: user.isActive,
          avatarUrl: user.avatarUrl,
          phone: user.phone,
          department: user.department,
          createdAt: user.createdAt,
        })),
        pagination: {
          currentPage: users.getCurrentPage(),
          lastPage: users.getLastPage(),
          perPage: users.getPerPage(),
          total: users.getTotal(),
        },
      },
    })
  }

  /**
   * Create a new user
   */
  async store({ request, response, auth }: HttpContext) {
    // Check permissions - only admin can create users
    if (auth.user?.role !== 'admin') {
      return response.forbidden({ message: 'Acesso negado' })
    }

    const { name, email, password, role, phone, department } = request.only([
      'name',
      'email',
      'password',
      'role',
      'phone',
      'department',
    ])

    // Validate required fields
    if (!name || !email || !password) {
      return response.badRequest({
        message: 'Nome, email e senha are obrigatórios',
      })
    }

    // Check if email already exists
    const existingUser = await User.findBy('email', email)
    if (existingUser && !existingUser.deletedAt) {
      return response.conflict({
        message: 'Email já cadastrado',
      })
    }

    // Create user
    const user = await User.create({
      id: randomUUID(),
      name,
      email,
      password, // Will be hashed by beforeSave hook
      role: role || 'user',
      phone: phone || null,
      department: department || null,
      isActive: true,
      failedAttempts: 0,
      lockedUntil: null,
    })

    // Audit log
    await User.auditLogs.create({
      userId: auth.user.id,
      action: 'CREATE',
      tableName: 'users',
      recordId: user.id,
      ipAddress: request.ip(),
      userAgent: request.header('user-agent'),
      newValues: { name, email, role: user.role },
    })

    return response.created({
      message: 'Usuário criado com sucesso',
      data: {
        id: user.id,
        name: user.name,
        email: user.email,
        role: user.role,
        isActive: user.isActive,
        createdAt: user.createdAt,
      },
    })
  }

  /**
   * Show a specific user
   */
  async show({ params, response, auth }: HttpContext) {
    const user = await User.find(params.id)

    if (!user || user.deletedAt) {
      return response.notFound({ message: 'Usuário não encontrado' })
    }

    // Check permissions
    if (auth.user?.role !== 'admin' && auth.user?.id !== user.id) {
      return response.forbidden({ message: 'Acesso negado' })
    }

    return response.ok({
      data: {
        id: user.id,
        name: user.name,
        email: user.email,
        role: user.role,
        isActive: user.isActive,
        avatarUrl: user.avatarUrl,
        phone: user.phone,
        department: user.department,
        createdAt: user.createdAt,
      },
    })
  }

  /**
   * Update a user
   */
  async update({ params, request, response, auth }: HttpContext) {
    const user = await User.find(params.id)

    if (!user || user.deletedAt) {
      return response.notFound({ message: 'Usuário não encontrado' })
    }

    // Check permissions
    if (auth.user?.role !== 'admin' && auth.user?.id !== user.id) {
      return response.forbidden({ message: 'Acesso negado' })
    }

    const oldValues = user.serialize()
    const { name, email, phone, department, isActive, role } = request.only([
      'name',
      'email',
      'phone',
      'department',
      'isActive',
      'role',
    ])

    // Check email uniqueness if changing email
    if (email && email !== user.email) {
      const existingUser = await User.findBy('email', email)
      if (existingUser && existingUser.id !== user.id && !existingUser.deletedAt) {
        return response.conflict({ message: 'Email já cadastrado' })
      }
    }

    // Only admin can change role
    if (role && auth.user?.role === 'admin') {
      user.role = role
    }

    // Update fields
    if (name) user.name = name
    if (email) user.email = email
    if (phone !== undefined) user.phone = phone
    if (department !== undefined) user.department = department
    if (isActive !== undefined && auth.user?.role === 'admin') user.isActive = isActive

    await user.save()

    // Audit log
    await User.auditLogs.create({
      userId: auth.user.id,
      action: 'UPDATE',
      tableName: 'users',
      recordId: user.id,
      ipAddress: request.ip(),
      userAgent: request.header('user-agent'),
      oldValues,
      newValues: user.serialize(),
    })

    return response.ok({
      message: 'Usuário atualizado com sucesso',
      data: {
        id: user.id,
        name: user.name,
        email: user.email,
        role: user.role,
        isActive: user.isActive,
        updatedAt: user.updatedAt,
      },
    })
  }

  /**
   * Update user password
   */
  async updatePassword({ request, response, auth }: HttpContext) {
    const { currentPassword, newPassword } = request.only(['currentPassword', 'newPassword'])

    if (!currentPassword || !newPassword) {
      return response.badRequest({ message: 'Senha atual e nova senha são obrigatórias' })
    }

    // Validate new password strength
    if (newPassword.length < 8) {
      return response.badRequest({ message: 'A senha deve ter pelo menos 8 caracteres' })
    }

    const user = await User.find(auth.user!.id)
    if (!user) {
      return response.notFound({ message: 'Usuário não encontrado' })
    }

    // Verify current password
    const isValid = await Hash.verify(user.password, currentPassword)
    if (!isValid) {
      return response.badRequest({ message: 'Senha atual inválida' })
    }

    // Update password
    user.password = newPassword
    user.failedAttempts = 0
    user.lockedUntil = null
    await user.save()

    // Audit log
    await User.auditLogs.create({
      userId: user.id,
      action: 'UPDATE_PASSWORD',
      tableName: 'users',
      recordId: user.id,
      ipAddress: request.ip(),
      userAgent: request.header('user-agent'),
    })

    return response.ok({ message: 'Senha atualizada com sucesso' })
  }

  /**
   * Soft delete a user (deactivate)
   */
  async destroy({ params, response, auth }: HttpContext) {
    // Only admin can delete users
    if (auth.user?.role !== 'admin') {
      return response.forbidden({ message: 'Acesso negado' })
    }

    const user = await User.find(params.id)
    if (!user || user.deletedAt) {
      return response.notFound({ message: 'Usuário não encontrado' })
    }

    // Prevent self-deletion
    if (user.id === auth.user.id) {
      return response.badRequest({ message: 'Não é possível excluir seu próprio usuário' })
    }

    const oldValues = user.serialize()

    // Soft delete
    user.deletedAt = new Date()
    user.isActive = false
    await user.save()

    // Audit log
    await User.auditLogs.create({
      userId: auth.user.id,
      action: 'DELETE',
      tableName: 'users',
      recordId: user.id,
      ipAddress: request.ip(),
      userAgent: request.header('user-agent'),
      oldValues,
    })

    return response.ok({ message: 'Usuário excluído com sucesso' })
  }
}