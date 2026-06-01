import type { HttpContextContract } from '@ioc:Adonis/Core/HttpContext'
import { User } from '#models/user'
import Hash from '@adonisjs/core/services/hash'
import jwt from 'jsonwebtoken'
import { randomUUID } from 'crypto'

const JWT_SECRET = process.env.JWT_SECRET || 'your-super-secret-jwt-key'
const REFRESH_TOKEN_SECRET = process.env.REFRESH_TOKEN_SECRET || 'your-super-secret-refresh-token-key'
const JWT_EXPIRES_IN = process.env.JWT_EXPIRES_IN || '15m'
const REFRESH_TOKEN_EXPIRES_IN = process.env.REFRESH_TOKEN_EXPIRES_IN || '7d'
const MAX_LOGIN_ATTEMPTS = parseInt(process.env.MAX_LOGIN_ATTEMPTS || '5')
const LOGIN_LOCKOUT_MINUTES = parseInt(process.env.LOGIN_LOCKOUT_MINUTES || '15')

export default class AuthController {
  async login({ request, response, auth }: HttpContextContract) {
    const { email, password } = request.only(['email', 'password'])
    const ipAddress = request.ip()
    const userAgent = request.header('user-agent') || ''

    try {
      // Find user by email
      const user = await User.findBy('email', email)

      if (!user || user.deletedAt) {
        return response.unauthorized({
          message: 'Credenciais inválidas',
        })
      }

      // Check if user is active
      if (!user.isActive) {
        return response.forbidden({
          message: 'Usuário inativo. Contate o administrador.',
        })
      }

      // Check if user is locked
      if (user.lockedUntil && user.lockedUntil > new Date()) {
        const lockMinutes = Math.ceil((user.lockedUntil.getTime() - Date.now()) / 60000)
        return response.tooManyRequests({
          message: `Usuário bloqueado por ${lockMinutes} minutos devido a múltiplas tentativas falhas.`,
        })
      }

      // Verify password
      const isValidPassword = await Hash.verify(user.password, password)

      if (!isValidPassword) {
        // Increment failed attempts
        user.failedAttempts += 1

        if (user.failedAttempts >= MAX_LOGIN_ATTEMPTS) {
          user.lockedUntil = new Date(Date.now() + LOGIN_LOCKOUT_MINUTES * 60 * 1000)
        }

        await user.save()

        const remainingAttempts = MAX_LOGIN_ATTEMPTS - user.failedAttempts
        return response.unauthorized({
          message: `Credenciais inválidas. Restam ${remainingAttempts} tentativas.`,
        })
      }

      // Reset failed attempts on successful login
      user.failedAttempts = 0
      user.lockedUntil = null
      await user.save()

      // Generate JWT token
      const token = jwt.sign(
        {
          id: user.id,
          email: user.email,
          role: user.role,
        },
        JWT_SECRET,
        { expiresIn: JWT_EXPIRES_IN }
      )

      // Generate refresh token
      const refreshToken = randomUUID()
      const refreshTokenExpiresAt = new Date(Date.now() + parseInt(REFRESH_TOKEN_EXPIRES_IN) * 24 * 60 * 60 * 1000)

      // Store refresh token in database
      await User.refreshTokens.create({
        userId: user.id,
        token: await Hash.make(refreshToken),
        expiresAt: refreshTokenExpiresAt,
        ipAddress,
      })

      // Log the login
      await User.auditLogs.create({
        userId: user.id,
        action: 'LOGIN',
        tableName: 'users',
        recordId: user.id,
        ipAddress,
        userAgent,
        newValues: { email: user.email, loginAt: new Date().toISOString() },
      })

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
      return response.internalServerError({
        message: 'Erro ao processar login',
      })
    }
  }

  async logout({ auth, response, request }: HttpContext) {
    const refreshToken = request.input('refreshToken')

    if (refreshToken) {
      // Revoke refresh token
      const tokens = await User.refreshTokens.query().where('token', refreshToken)
      for (const tokenRecord of tokens) {
        tokenRecord.isRevoked = true
        await tokenRecord.save()
      }
    }

    return response.ok({ message: 'Logout realizado com sucesso' })
  }

  async refreshToken({ request, response }: HttpContext) {
    const { refreshToken } = request.only(['refreshToken'])

    if (!refreshToken) {
      return response.badRequest({ message: 'Refresh token é obrigatório' })
    }

    try {
      // Find refresh token in database
      const tokenRecords = await User.refreshTokens.query().where('token', refreshToken).limit(1)

      if (tokenRecords.length === 0) {
        return response.unauthorized({ message: 'Refresh token inválido' })
      }

      const tokenRecord = tokenRecords[0]

      // Check if token is revoked
      if (tokenRecord.isRevoked) {
        return response.unauthorized({ message: 'Refresh token foi revogado' })
      }

      // Check if token is expired
      if (tokenRecord.expiresAt < new Date()) {
        tokenRecord.isRevoked = true
        await tokenRecord.save()
        return response.unauthorized({ message: 'Refresh token expirado' })
      }

      // Get user
      const user = await User.find(tokenRecord.userId)
      if (!user || !user.isActive || user.deletedAt) {
        return response.unauthorized({ message: 'Usuário não encontrado ou inativo' })
      }

      // Revoke old token
      tokenRecord.isRevoked = true
      await tokenRecord.save()

      // Generate new JWT token
      const newToken = jwt.sign(
        {
          id: user.id,
          email: user.email,
          role: user.role,
        },
        JWT_SECRET,
        { expiresIn: JWT_EXPIRES_IN }
      )

      // Generate new refresh token
      const newRefreshToken = randomUUID()
      const newRefreshTokenExpiresAt = new Date(Date.now() + parseInt(REFRESH_TOKEN_EXPIRES_IN) * 24 * 60 * 60 * 1000)

      // Store new refresh token
      await User.refreshTokens.create({
        userId: user.id,
        token: await Hash.make(newRefreshToken),
        expiresAt: newRefreshTokenExpiresAt,
        ipAddress: request.ip(),
      })

      return response.ok({
        message: 'Token atualizado com sucesso',
        data: {
          token: newToken,
          refreshToken: newRefreshToken,
          expiresIn: JWT_EXPIRES_IN,
        },
      })
    } catch (error) {
      return response.internalServerError({ message: 'Erro ao atualizar token' })
    }
  }

  async me({ auth, response }: HttpContext) {
    if (!auth.user) {
      return response.unauthorized({ message: 'Usuário não autenticado' })
    }

    const user = await User.find(auth.user.id)
    if (!user || user.deletedAt) {
      return response.notFound({ message: 'Usuário não encontrado' })
    }

    return response.ok({
      data: {
        id: user.id,
        name: user.name,
        email: user.email,
        role: user.role,
        avatarUrl: user.avatarUrl,
        phone: user.phone,
        department: user.department,
        isActive: user.isActive,
        createdAt: user.createdAt,
      },
    })
  }
}