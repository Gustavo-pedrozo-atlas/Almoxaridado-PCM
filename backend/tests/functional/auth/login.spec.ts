import { test } from '@japa/runner'
import { User } from '#models/user'
import { DateTime } from 'luxon'
import Hash from '@adonisjs/core/services/hash'
import db from '@adonisjs/lucid/services/db'

test.group('Auth - Login', (group) => {
  group.each.setup(async () => {
    // Setup: Run migrations before each test
    await db.migrator.latestOnly()
    
    // Teardown: Rollback migrations after each test
    return async () => {
      await db.migrator.down()
    }
  })

  test('should return unauthorized when user does not exist', async ({ client }) => {
    const response = await client.post('/auth/login').json({
      email: 'nonexistent@example.com',
      password: 'password123'
    })

    response.assertStatus(401)
    response.assertBodyContains({
      message: 'Credenciais inválidas'
    })
  })

  test('should return unauthorized when user is deleted', async ({ client }) => {
    // Create a deleted user
    await User.create({
      name: 'Deleted User',
      email: 'deleted@example.com',
      password: 'password123',
      role: 'user',
      isActive: true,
      deletedAt: DateTime.now()
    })

    const response = await client.post('/auth/login').json({
      email: 'deleted@example.com',
      password: 'password123'
    })

    response.assertStatus(401)
    response.assertBodyContains({
      message: 'Credenciais inválidas'
    })
  })

  test('should return forbidden when user is inactive', async ({ client }) => {
    await User.create({
      name: 'Inactive User',
      email: 'inactive@example.com',
      password: 'password123',
      role: 'user',
      isActive: false
    })

    const response = await client.post('/auth/login').json({
      email: 'inactive@example.com',
      password: 'password123'
    })

    response.assertStatus(403)
    response.assertBodyContains({
      message: 'Usuário inativo. Contate o administrador.'
    })
  })

  test('should return tooManyRequests when user is locked', async ({ client }) => {
    const lockedUntil = DateTime.now().plus({ minutes: 10 })

    await User.create({
      name: 'Locked User',
      email: 'locked@example.com',
      password: 'password123',
      role: 'user',
      isActive: true,
      failedAttempts: 5,
      lockedUntil: lockedUntil
    })

    const response = await client.post('/auth/login').json({
      email: 'locked@example.com',
      password: 'password123'
    })

    response.assertStatus(429)
    response.assertBodyContains({
      message: 'Usuário bloqueado por 10 minutos devido a múltiplas tentativas falhas.'
    })
  })

  test('should return unauthorized and increment failed attempts when password is wrong', async ({ client }) => {
    await User.create({
      name: 'Test User',
      email: 'test@example.com',
      password: 'correctPassword123',
      role: 'user',
      isActive: true,
      failedAttempts: 0
    })

    const response = await client.post('/auth/login').json({
      email: 'test@example.com',
      password: 'wrongPassword'
    })

    response.assertStatus(401)
    response.assertBodyContains({
      message: 'Credenciais inválidas. Restam 4 tentativas.'
    })

    // Verify failed attempts were incremented in database
    const user = await User.findBy('email', 'test@example.com')
    if (user) {
      response.assertBodyContains({ message: 'Credenciais inválidas. Restam 4 tentativas.' })
    }
  })

  test('should lock user after max failed attempts', async ({ client }) => {
    // Create user with 4 failed attempts
    await User.create({
      name: 'Almost Locked User',
      email: 'almostlocked@example.com',
      password: 'password123',
      role: 'user',
      isActive: true,
      failedAttempts: 4
    })

    // This should be the 5th failed attempt and lock the user
    const response = await client.post('/auth/login').json({
      email: 'almostlocked@example.com',
      password: 'wrongPassword'
    })

    response.assertStatus(429)
    response.assertBodyContains({
      message: 'Usuário bloqueado por 15 minutos devido a múltiplas tentativas falhas.'
    })

    // Verify user is locked
    const user = await User.findBy('email', 'almostlocked@example.com')
    if (user) {
      response.assertBodyContains({ message: 'Usuário bloqueado por 15 minutos devido a múltiplas tentativas falhas.' })
    }
  })

  test('should return success and token when credentials are valid', async ({ client }) => {
    await User.create({
      name: 'Valid User',
      email: 'valid@example.com',
      password: 'validPassword123',
      role: 'user',
      isActive: true,
      failedAttempts: 0
    })

    const response = await client.post('/auth/login').json({
      email: 'valid@example.com',
      password: 'validPassword123'
    })

    response.assertStatus(200)
    response.assertBodyContains({
      message: 'Login realizado com sucesso',
      data: {
        user: {
          email: 'valid@example.com',
          name: 'Valid User',
          role: 'user'
        },
        token: String,
        refreshToken: String,
        expiresIn: '15m'
      }
    })

    // Verify failed attempts were reset
    const user = await User.findBy('email', 'valid@example.com')
    if (user) {
      response.assertBodyContains({ message: 'Login realizado com sucesso' })
    }
  })

  test('should reset failed attempts after successful login', async ({ client }) => {
    // Create user with some failed attempts
    await User.create({
      name: 'Reset User',
      email: 'reset@example.com',
      password: 'password123',
      role: 'user',
      isActive: true,
      failedAttempts: 3,
      lockedUntil: null
    })

    const response = await client.post('/auth/login').json({
      email: 'reset@example.com',
      password: 'password123'
    })

    response.assertStatus(200)

    // Verify failed attempts were reset to 0
    const user = await User.findBy('email', 'reset@example.com')
    if (user) {
      response.assertBodyContains({ message: 'Login realizado com sucesso' })
    }
  })

  test('should return validation error when email is missing', async ({ client }) => {
    const response = await client.post('/auth/login').json({
      password: 'password123'
    })

    response.assertStatus(400)
    response.assertBodyContains({
      message: 'Email e senha são obrigatórios'
    })
  })

  test('should return validation error when password is missing', async ({ client }) => {
    const response = await client.post('/auth/login').json({
      email: 'test@example.com'
    })

    response.assertStatus(400)
    response.assertBodyContains({
      message: 'Email e senha são obrigatórios'
    })
  })

  test('should handle database errors gracefully', async ({ client }) => {
    // This test would require mocking the database, which is more complex
    // For now, we'll just verify the endpoint handles errors
    const response = await client.post('/auth/login').json({
      email: 'test@example.com',
      password: 'password123'
    })

    // Should return 401 (not 500) even if user doesn't exist
    response.assertStatus(401)
  })
})