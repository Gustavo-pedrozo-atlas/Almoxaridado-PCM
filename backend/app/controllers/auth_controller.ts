import type { HttpContext } from '@adonisjs/core/http'
import db from '@adonisjs/lucid/services/db'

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
      console.log('Step 1: Querying database...')
      
      // Find user by email using raw query
      const user = await db.from('users').where('email', email).first()
      
      // eslint-disable-next-line no-console
      console.log('Step 2: User found:', user ? 'yes' : 'no')
      
      if (!user) {
        return response.unauthorized({ message: 'Credenciais inválidas' })
      }
      
      // eslint-disable-next-line no-console
      console.log('Step 3: User details:', { id: user.id, email: user.email, is_active: user.is_active, password: user.password.substring(0, 30) + '...' })

      // Check if user is deleted
      if (user.deleted_at) {
        return response.unauthorized({ message: 'Credenciais inválidas' })
      }

      // Check if user is active
      if (!user.is_active) {
        return response.forbidden({ message: 'Usuário inativo. Contate o administrador.' })
      }

      // Verify password using Hash service
      const Hash = (await import('@adonisjs/core/services/hash')).default
      // eslint-disable-next-line no-console
      console.log('Step 4: Verifying password...')
      const isValidPassword = await Hash.verify(user.password, password)
      
      // eslint-disable-next-line no-console
      console.log('Step 5: Password valid:', isValidPassword)

      if (!isValidPassword) {
        return response.unauthorized({ message: 'Credenciais inválidas' })
      }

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
            avatarUrl: user.avatar_url,
          },
          token: 'mock-token-' + user.id,
          refreshToken: 'mock-refresh-' + user.id,
          expiresIn: '15m',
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
      data: { token: 'new-token', expiresIn: '15m' },
    })
  }

  async me({ response }: HttpContext) {
    return response.ok({ message: 'User info' })
  }
}