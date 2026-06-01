import type { HttpContext } from '@adonisjs/core/http'
import type { NextFn } from '@adonisjs/core/types/http'
import type { Authenticators } from '@adonisjs/auth/types'

/**
 * Auth middleware is used to authenticate HTTP requests and deny access to
 * unauthenticated users.
 */
export default class AuthMiddleware {
  /**
   * The URL to redirect to when authentication fails
   */
  redirectTo = '/login'

  async handle(
    ctx: HttpContext,
    next: NextFn,
    guards: (keyof Authenticators)[] = []
  ) {
    const { auth, response } = ctx

    // Check if user is authenticated with any guard
    if (guards.length === 0) {
      if (!auth.user) {
        return response.unauthorized({
          message: 'Usuário não autenticado',
        })
      }
    } else {
      let authenticated = false
      for (const guard of guards) {
        if (await auth.use(guard).check()) {
          authenticated = true
          break
        }
      }
      if (!authenticated) {
        return response.unauthorized({
          message: 'Usuário não autenticado',
        })
      }
    }

    // Check if user is active
    if (auth.user && !auth.user.isActive) {
      return response.forbidden({
        message: 'Usuário inativo. Contate o administrador.',
      })
    }

    await next()
  }
}