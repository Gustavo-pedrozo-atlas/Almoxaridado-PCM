import { test } from '@japa/runner'
import { User } from '#models/user'
import { DateTime } from 'luxon'
import Hash from '@adonisjs/core/services/hash'

test.group('User Model', () => {
  test('should hash password before save', async ({ assert }) => {
    const user = new User()
    user.name = 'Test User'
    user.email = 'test@example.com'
    user.password = 'plainPassword123'
    user.role = 'user'
    user.isActive = true

    // Before save, password should be hashed via beforeSave hook
    // We need to manually trigger the hook or save to database
    await user.save()

    assert.notEqual(user.password, 'plainPassword123')
    assert.isTrue(user.password.startsWith('$'))
    
    // Verify the hash can be validated
    const isValid = await Hash.verify(user.password, 'plainPassword123')
    assert.isTrue(isValid)
  })

  test('should verify password correctly', async ({ assert }) => {
    const user = new User()
    user.name = 'Test User'
    user.email = 'test@example.com'
    user.password = 'correctPassword123'
    user.role = 'user'
    user.isActive = true

    await user.save()

    const isValid = await Hash.verify(user.password, 'correctPassword123')
    assert.isTrue(isValid)

    const isInvalid = await Hash.verify(user.password, 'wrongPassword')
    assert.isFalse(isInvalid)
  })

  test('should have default role as user', async ({ assert }) => {
    const user = new User()
    user.name = 'Default Role User'
    user.email = 'default@example.com'
    user.password = 'password123'
    user.isActive = true

    // Role should be set to 'user' by default if not specified
    // This depends on the database default or model default
    await user.save()

    assert.equal(user.role, 'user')
  })

  test('should have isActive default to true', async ({ assert }) => {
    const user = new User()
    user.name = 'Active User'
    user.email = 'active@example.com'
    user.password = 'password123'

    // If isActive is not set, it should default to true
    // This depends on database default
    await user.save()

    assert.isTrue(user.isActive)
  })

  test('should increment failed attempts', async ({ assert }) => {
    const user = new User()
    user.name = 'Test User'
    user.email = 'test@example.com'
    user.password = 'password123'
    user.role = 'user'
    user.isActive = true
    user.failedAttempts = 0

    await user.save()

    user.failedAttempts += 1
    await user.save()

    assert.equal(user.failedAttempts, 1)
  })

  test('should set lockedUntil timestamp', async ({ assert }) => {
    const user = new User()
    user.name = 'Locked User'
    user.email = 'locked@example.com'
    user.password = 'password123'
    user.role = 'user'
    user.isActive = true
    user.failedAttempts = 5

    const lockTime = DateTime.now().plus({ minutes: 15 })
    user.lockedUntil = lockTime

    await user.save()

    assert.isNotNull(user.lockedUntil)
    assert.equal(user.lockedUntil?.toMillis(), lockTime.toMillis())
  })

  test('should reset failed attempts and lockedUntil when password changes', async ({ assert }) => {
    const user = new User()
    user.name = 'Reset User'
    user.email = 'reset@example.com'
    user.password = 'oldPassword123'
    user.role = 'user'
    user.isActive = true
    user.failedAttempts = 3
    user.lockedUntil = DateTime.now().plus({ minutes: 10 })

    await user.save()

    // Change password
    user.password = 'newPassword123'
    await user.save()

    // The beforeUpdate hook should reset failedAttempts and lockedUntil
    assert.equal(user.failedAttempts, 0)
    assert.isNull(user.lockedUntil)
  })

  test('should mark user as deleted', async ({ assert }) => {
    const user = new User()
    user.name = 'Deleted User'
    user.email = 'deleted@example.com'
    user.password = 'password123'
    user.role = 'user'
    user.isActive = true

    await user.save()

    user.deletedAt = DateTime.now()
    await user.save()

    assert.isNotNull(user.deletedAt)
  })

  test('should have createdAt timestamp', async ({ assert }) => {
    const user = new User()
    user.name = 'Test User'
    user.email = 'test@example.com'
    user.password = 'password123'
    user.role = 'user'
    user.isActive = true

    await user.save()

    assert.isNotNull(user.createdAt)
  })

  test('should have updatedAt timestamp', async ({ assert }) => {
    const user = new User()
    user.name = 'Test User'
    user.email = 'test@example.com'
    user.password = 'password123'
    user.role = 'user'
    user.isActive = true

    await user.save()

    assert.isNotNull(user.updatedAt)
  })

  test('should update updatedAt on save', async ({ assert }) => {
    const user = new User()
    user.name = 'Test User'
    user.email = 'test@example.com'
    user.password = 'password123'
    user.role = 'user'
    user.isActive = true

    await user.save()

    const originalUpdatedAt = user.updatedAt

    // Wait a bit to ensure timestamp changes
    await new Promise(resolve => setTimeout(resolve, 10))

    user.name = 'Updated Name'
    await user.save()

    assert.isNotNull(user.updatedAt)
    // updatedAt should be different from original
    assert.notEqual(user.updatedAt?.toMillis(), originalUpdatedAt?.toMillis())
  })
})