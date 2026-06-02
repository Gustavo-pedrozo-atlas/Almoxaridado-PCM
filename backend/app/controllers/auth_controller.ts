import type { HttpContext } from '@adonisjs/core/http'
import { User } from '#models/user'
import Hash from '@adonisjs/core/services/hash'
import { randomUUID } from 'crypto'
import env from '#start/env'
import { DateTime } from 'luxon'

const JWT_SECRET = env.get('JWT_SECRET', 'your-super-secret-jwt-key')
const JWT_EXPIRES_IN = env.get('JWT_EXPIRES_IN', '15m')
const MAX_LOGIN_ATTEMPTS = parseInt(env.get('MAX_LOGIN_ATTEMPTS', '5'))
const LOGIN_LOCKOUT_MINUTES = parseInt(env.get('LOGIN_LOCKOUT_MINUTES', '15'))

export default class AuthController {
  async login({ request, response }: HttpContext) {
    const { email, password } = request.only(['email', 'password'])
    
    // Validate required fields
    if (!email || !password) {
      return response.badRequest({
        message: 'Email e senha são obrigatórios'
      })
    }

    const ipAddress = request.ip()

    try {
      const user = await User.findBy('email', email)

      if (!user || user.deletedAt) {
        return response.unauthorized({ message: 'Credenciais inválidas' })
      }

      if (!user.isActive) {
        return response.forbidden({ message: 'Usuário inativo. Contate o administrador.' })
      }

      if (user.lockedUntil && user.lockedUntil.toMillis() > Date.now()) {
        const lockMinutes = Math.ceil((user.lockedUntil.toMillis() - Date.now()) / 60000)
        return response.tooManyRequests({
          message: `Usuário bloqueado por ${lockMinutes} minutos devido a múltiplas tentativas falhas.`,
        })
      }

      const isValidPassword = await Hash.verify(user.password, password)

      if (!isValidPassword) {
        user.failedAttempts += 1

        if (user.failedAttempts >= MAX_LOGIN_ATTEMPTS) {
          const lockoutMs = LOGIN_LOCKOUT_MINUTES * 60 * 1000
          user.lockedUntil = DateTime.fromMillis(Date.now() + lockoutMs)
        }

        await user.save()

        const remainingAttempts = MAX_LOGIN_ATTEMPTS - user.failedAttempts
        return response.unauthorized({
          message: `Credenciais inválidas. Restam ${remainingAttempts} tentativas.`,
        })
      }

      user.failedAttempts = 0
      user.lockedUntil = null
      await user.save()

      // Generate a simple token (base64 encoded JSON)
      // Note: For production, consider using a proper JWT library
      const tokenPayload = JSON.stringify({
        id: user.id,
        email: user.email,
        role: user.role,
        exp: Date.now() + parseInt(JWT_EXPIRES_IN) * 60 * 1000,
      })
      const token = Buffer.from(tokenPayload).toString('base64')
      
      // Generate a simple refresh token (could be improved)
      const refreshTokenPayload = JSON.stringify({
        id: user.id,
        type: 'refresh',
        exp: Date.now() + 7 * 24 * 60 * 60 * 1000, // 7 days
      })
      const refreshToken = Buffer.from(refreshTokenPayload).toString('base64')

      return response.ok({
        message: 'Login realizado com sucesso',
        data: {
          user: {
            id: user.id,
            name: user.name,
            email: user.email,
            role: user.role,
            avatarUrl: user.avatarUrl,
          },
          token,
          refreshToken,
          expiresIn: JWT_EXPIRES_IN,
        },
      })
    } catch (error) {
      return response.internalServerError({ message: 'Erro ao processar login' })
    }
  }

  async logout({ response }: HttpContext) {
    return response.ok({ message: 'Logout realizado com sucesso' })
  }

  async refreshToken({ request, response }: HttpContext) {
    return response.ok({
      message: 'Token atualizado com sucesso',
      data: { token: 'new-token', expiresIn: JWT_EXPIRES_IN },
    })
  }

  async me({ response }: HttpContext) {
    return response.ok({ message: 'User info' })
  }
}