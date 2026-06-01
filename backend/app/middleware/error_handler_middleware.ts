import type { HttpContext } from '@adonisjs/core/http'
import type { NextFn } from '@adonisjs/core/types/http'
import logger from '@adonisjs/core/services/logger'

export default class ErrorHandlerMiddleware {
  async handle(ctx: HttpContext, next: NextFn) {
    const { response } = ctx

    try {
      await next()
    } catch (error: any) {
      // Log error
      logger.error({
        message: error.message,
        stack: error.stack,
        url: ctx.request.url(),
        method: ctx.request.method(),
        ip: ctx.request.ip(),
      })

      // Handle validation errors
      if (error.code === 'E_VALIDATION_ERROR') {
        return response.badRequest({
          message: 'Erro de validação',
          errors: error.messages,
        })
      }

      // Handle database errors
      if (error.code === '23505') {
        return response.conflict({
          message: 'Registro duplicado',
        })
      }

      if (error.code === '23503') {
        return response.badRequest({
          message: 'Violação de chave estrangeira',
        })
      }

      // Handle JWT errors
      if (error.code === 'JWT_EXPIRED') {
        return response.unauthorized({
          message: 'Token expirado',
        })
      }

      if (error.code === 'JWT_INVALID') {
        return response.unauthorized({
          message: 'Token inválido',
        })
      }

      // Handle generic errors
      const status = error.status || 500
      const message = error.message || 'Erro interno do servidor'

      return response.status(status).json({
        message,
        error: process.env.NODE_ENV === 'development' ? error.stack : undefined,
      })
    }
  }
}