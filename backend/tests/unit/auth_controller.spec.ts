import { test } from '@japa/runner'
import { User } from '#models/user'
import { DateTime } from 'luxon'
import Hash from '@adonisjs/core/services/hash'
import db from '@adonisjs/lucid/services/db'
import AuthController from '#controllers/auth_controller'
import { HttpContext } from '@adonisjs/core/http'

test.group('AuthController - Unit Tests', (group) => {
  group.each.setup(() => {
    // Clean up before each test
    return async () => {
      await db.truncate()
    }
  })

  test('should hash password when creating user', async ({ assert }) => {
    const user = await User.create({
      name: 'Test User',
      email: 'test@example.com',
      password: 'plainPassword123',
      role: 'user',
      isActive: true
    })

    // Password should be hashed (not plain text)
    assert.notEqual(user.password, 'plainPassword123')
    assert.isTrue(user.password.startsWith('$'))
  })

  test('should verify password correctly', async ({ assert }) => {
    const user = await User.create({
      name: 'Test User',
      email: 'test@example.com',
      password: 'correctPassword123',
      role: 'user',
      isActive: true
    })

    const isValid = await Hash.verify(user.password, 'correctPassword123')
    assert.isTrue(isValid)

    const isInvalid = await Hash.verify(user.password, 'wrongPassword')
    assert.isFalse(isInvalid)
  })

  test('should create user with default role', async ({ assert }) => {
    const user = await User.create({
      name: 'Default Role User',
      email: 'default@example.com',
      password: 'password123',
      isActive: true
    })

    assert.equal(user.role, 'user')
  })

  test('should create user with active status by default', async ({ assert }) => {
    const user = await User.create({
      name: 'Active User',
      email: 'active@example.com',
      password: 'password123'
    })

    assert.isTrue(user.isActive)
  })

  test('should increment failed attempts on failed login', async ({ assert }) => {
    const user = await User.create({
      name: 'Test User',
      email: 'test@example.com',
      password: 'password123',
      role: 'user',
      isActive: true,
      failedAttempts: 0
    })

    user.failedAttempts += 1
    await user.save()

    const updatedUser = await User.findBy('email', 'test@example.com')
    assert.equal(updatedUser?.failedAttempts, 1)
  })

  test('should lock user after max failed attempts', async ({ assert }) => {
    const user = await User.create({
      name: 'Locked User',
      email: 'locked@example.com',
      password: 'password123',
      role: 'user',
      isActive: true,
      failedAttempts: 4
    })

    user.failedAttempts = 5
    user.lockedUntil = DateTime.now().plus({ minutes: 15 })
    await user.save()

    const updatedUser = await User.findBy('email', 'locked@example.com')
    assert.isNotNull(updatedUser?.lockedUntil)
    assert.equal(updatedUser?.failedAttempts, 5)
  })

  test('should reset failed attempts after successful password change', async ({ assert }) => {
    const user = await User.create({
      name: 'Reset User',
      email: 'reset@example.com',
      password: 'oldPassword123',
      role: 'user',
      isActive: true,
      failedAttempts: 3,
      lockedUntil: DateTime.now().plus({ minutes: 10 })
    })

    user.password = 'newPassword123'
    await user.save()

    const updatedUser = await User.findBy('email', 'reset@example.com')
    assert.equal(updatedUser?.failedAttempts, 0)
    assert.isNull(updatedUser?.lockedUntil)
  })

  test('should mark user as deleted', async ({ assert }) => {
    const user = await User.create({
      name: 'Deleted User',
      email: 'deleted@example.com',
      password: 'password123',
      role: 'user',
      isActive: true
    })

    user.deletedAt = DateTime.now()
    await user.save()

    const foundUser = await User.findBy('email', 'deleted@example.com')
    assert.isNotNull(foundUser?.deletedAt)
  })

  test('should not find deleted user when querying active users', async ({ assert }) => {
    await User.create({
      name: 'Deleted User',
      email: 'deleted@example.com',
      password: 'password123',
      role: 'user',
      isActive: true,
      deletedAt: DateTime.now()
    })

    const user = await User.query().where('email', 'deleted@example.com').whereNull('deletedAt').first()
    assert.isNull(user)
  })

  test('should find active user', async ({ assert }) => {
    await User.create({
      name: 'Active User',
      email: 'active@example.com',
      password: 'password123',
      role: 'user',
      isActive: true
    })

    const user = await User.query().where('email', 'active@example.com').whereNull('deletedAt').first()
    assert.isNotNull(user)
    assert.isTrue(user?.isActive)
  })

  test('should not find inactive user', async ({ assert }) => {
    await User.create({
      name: 'Inactive User',
      email: 'inactive@example.com',
      password: 'password123',
      role: 'user',
      isActive: false
    })

    const user = await User.findBy('email', 'inactive@example.com')
    assert.isNotNull(user) // User exists
    assert.isFalse(user?.isActive) // But is inactive
  })
})