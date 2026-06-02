import type { HttpContext } from '@adonisjs/core/http'
import { User } from '#models/user'
import Hash from '@adonisjs/core/services/hash'
import env from '#start/env'
import { DateTime } from 'luxon'

const JWT_EXPIRES_IN = env.get('JWT_EXPIRES_IN', '15m')
const MAX_LOGIN_ATTEMPTS = parseInt(env.get('MAX_LOGIN_ATTEMPTS', '5'))
const LOGIN_LOCKOUT_MINUTES = parseInt(env.get('LOGIN_LOCKOUT_MINUTES', '15'))

export default class AuthController {
  async login({ request, response }: HttpContext) {
    // eslint-disable-next-line no-console
    console.log('=== LOGIN ATTEMPT ===')
    
    const email = request.input('email')
    const password = request.input('password')
    
    // eslint-disable-next-line no-console
    console.log('Email:', email)
    // eslint-disable-next-line no-console
    console.log('Password:', password ? '***' : 'empty')
    
    if (!email || !password) {
      return response.badRequest({ message: 'Email e senha são obrigatórios' })
    }

    try {
      // eslint-disable-next-line no-console
      console.log('Step 1: Looking for user with email:', email)
      
      // Find user by email
      const user = await User.findBy('email', email)
      
      // eslint-disable-next-line no-console
      console.log('Step 2: User found:', user ? 'yes' : 'no')
      
      if (!user) {
        return response.unauthorized({ message: 'Credenciais inválidas' })
      }
      
      // eslint-disable-next-line no-console
      console.log('Step 3: User details:', { id: user.id, email: user.email, isActive: user.isActive })

      // Check if user is deleted
      if (user.deletedAt) {
        return response.unauthorized({ message: 'Credenciais inválidas' })
      }

      // Check if user is active
      if (!user.isActive) {
        return response.forbidden({ message: 'Usuário inativo. Contate o administrador.' })
      }

      // Check if user is locked due to multiple failed attempts
      if (user.lockedUntil && user.lockedUntil.toMillis() > Date.now()) {
        const lockMinutes = Math.ceil((user.lockedUntil.toMillis() - Date.now()) / 60000)
        return response.tooManyRequests({
          message: `Usuário bloqueado por ${lockMinutes} minutos devido a múltiplas tentativas falhas.`,
        })
      }

      // Verify password
      // eslint-disable-next-line no-console
      console.log('Step 4: Verifying password...')
      const isValidPassword = await Hash.verify(user.password, password)
      
      // eslint-disable-next-line no-console
      console.log('Step 5: Password valid:', isValidPassword)

      if (!isValidPassword) {
        // Increment failed attempts
        user.failedAttempts += 1

        // Lock user after max attempts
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

      // Reset failed attempts and lock on successful login
      user.failedAttempts = 0
      user.lockedUntil = null
      await user.save()

      // Generate access token (base64 encoded JSON - simple implementation)
      const tokenPayload = JSON.stringify({
        id: user.id,
        email: user.email,
        role: user.role,
        exp: Date.now() + parseInt(JWT_EXPIRES_IN) * 60 * 1000,
      })
      const token = Buffer.from(tokenPayload).toString('base64')
      
      // Generate refresh token
      const refreshTokenPayload = JSON.stringify({
        id: user.id,
        type: 'refresh',
        exp: Date.now() + 7 * 24 * 60 * 60 * 1000, // 7 days
      })
      const refreshToken = Buffer.from(refreshTokenPayload).toString('base64')

      // eslint-disable-next-line no-console
      console.log('Login successful for user:', email)
      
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
      // eslint-disable-next-line no-console
      console.error('Login error:', error)
      return response.internalServerError({ message: 'Erro ao processar login' })
    }
  }

  async logout({ response }: HttpContext) {
    return response.ok({ message: 'Logout realizado com sucesso' })
  }

  async refreshToken({ response }: HttpContext) {
    return response.ok({
      message: 'Token atualizado com sucesso',
      data: { token: 'new-token', expiresIn: JWT_EXPIRES_IN },
    })
  }

  async me({ response }: HttpContext) {
    return response.ok({ message: 'User info' })
  }
}