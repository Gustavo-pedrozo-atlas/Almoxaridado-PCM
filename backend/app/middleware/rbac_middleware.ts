import type { HttpContext } from '@adonisjs/core/http'
import type { NextFn } from '@adonisjs/core/types/http'
import type { UserRole } from '#models/user'

/**
 * RBAC (Role-Based Access Control) middleware
 * Controls access based on user roles
 */
export default class RbacMiddleware {
  async handle(
    ctx: HttpContext,
    next: NextFn,
    allowedRoles: UserRole[] = []
  ) {
    const { auth, response } = ctx

    // Check if user is authenticated
    if (!auth.user) {
      return response.unauthorized({
        message: 'Usuário não autenticado',
      })
    }

    // If no roles specified, allow all authenticated users
    if (allowedRoles.length === 0) {
      await next()
      return
    }

    // Check if user has required role
    const userRole = auth.user.role
    if (!allowedRoles.includes(userRole)) {
      return response.forbidden({
        message: 'Acesso negado. Permissões insuficientes.',
      })
    }

    await next()
  }
}