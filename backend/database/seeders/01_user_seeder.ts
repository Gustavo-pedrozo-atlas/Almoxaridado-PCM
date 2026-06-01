import { BaseSeeder } from '@adonisjs/lucid/seeders'
import User from '#models/user'
import { randomUUID } from 'crypto'

export default class extends BaseSeeder {
  async run() {
    // Check if admin already exists
    const existingAdmin = await User.findBy('email', 'admin@pcm.com.br')
    if (!existingAdmin) {
      await User.create({
        id: randomUUID(),
        name: 'Administrador',
        email: 'admin@pcm.com.br',
        password: 'admin123', // Will be hashed by beforeSave hook
        role: 'admin',
        isActive: true,
        phone: null,
        department: 'PCM',
        failedAttempts: 0,
        lockedUntil: null,
      })
    }

    // Create sample users
    const users = [
      {
        name: 'João Silva',
        email: 'joao@pcm.com.br',
        password: 'user123',
        role: 'user',
      },
      {
        name: 'Maria Santos',
        email: 'maria@pcm.com.br',
        password: 'user123',
        role: 'user',
      },
      {
        name: 'Visualizador',
        email: 'viewer@pcm.com.br',
        password: 'viewer123',
        role: 'viewer',
      },
    ]

    for (const userData of users) {
      const existing = await User.findBy('email', userData.email)
      if (!existing) {
        await User.create({
          id: randomUUID(),
          name: userData.name,
          email: userData.email,
          password: userData.password,
          role: userData.role as 'admin' | 'user' | 'viewer',
          isActive: true,
          phone: null,
          department: 'PCM',
          failedAttempts: 0,
          lockedUntil: null,
        })
      }
    }
  }
}