import { BaseSeeder } from '@adonisjs/lucid/seeders'
import { Category } from '#models/category'
import { Part } from '#models/part'
import { randomUUID } from 'crypto'

export default class extends BaseSeeder {
  async run() {
    // Create categories
    const categories = [
      { name: 'Elétrica', description: 'Materiais e componentes elétricos' },
      { name: 'Mecânica', description: 'Peças e componentes mecânicos' },
      { name: 'Hidráulica', description: 'Componentes hidráulicos' },
      { name: 'Pneumática', description: 'Componentes pneumáticos' },
      { name: 'Instrumentação', description: 'Instrumentos de medição e controle' },
      { name: 'Consumíveis', description: 'Materiais de consumo geral' },
    ]

    const categoryMap = new Map<string, string>()

    for (const cat of categories) {
      const existing = await Category.findBy('name', cat.name)
      if (!existing) {
        const category = await Category.create({
          id: randomUUID(),
          name: cat.name,
          description: cat.description,
          isActive: true,
        })
        categoryMap.set(cat.name, category.id)
      } else {
        categoryMap.set(cat.name, existing.id)
      }
    }

    // Create sample parts
    const parts = [
      {
        code: 'ELE-001',
        name: 'Cabo Elétrico 10mm',
        categoryId: categoryMap.get('Elétrica'),
        unit: 'metro',
        minStock: 100,
        maxStock: 500,
        currentStock: 250,
        location: 'A1-01',
      },
      {
        code: 'ELE-002',
        name: 'Disjuntor 20A',
        categoryId: categoryMap.get('Elétrica'),
        unit: 'unidade',
        minStock: 20,
        maxStock: 100,
        currentStock: 45,
        location: 'A1-02',
      },
      {
        code: 'MEC-001',
        name: 'Rolamento 6205',
        categoryId: categoryMap.get('Mecânica'),
        unit: 'unidade',
        minStock: 10,
        maxStock: 50,
        currentStock: 25,
        location: 'B1-01',
      },
      {
        code: 'MEC-002',
        name: 'Correia V A-60',
        categoryId: categoryMap.get('Mecânica'),
        unit: 'unidade',
        minStock: 5,
        maxStock: 20,
        currentStock: 12,
        location: 'B1-02',
      },
      {
        code: 'HID-001',
        name: 'Mangueira Hidráulica 1/2"',
        categoryId: categoryMap.get('Hidráulica'),
        unit: 'metro',
        minStock: 50,
        maxStock: 200,
        currentStock: 0, // Critical stock
        location: 'C1-01',
      },
      {
        code: 'HID-002',
        name: 'Válvula Solenoide 1/4"',
        categoryId: categoryMap.get('Hidráulica'),
        unit: 'unidade',
        minStock: 5,
        maxStock: 20,
        currentStock: 3, // Minimum stock
        location: 'C1-02',
      },
      {
        code: 'PNE-001',
        name: 'Cilindro Pneumático 50mm',
        categoryId: categoryMap.get('Pneumática'),
        unit: 'unidade',
        minStock: 3,
        maxStock: 10,
        currentStock: 7,
        location: 'D1-01',
      },
      {
        code: 'INS-001',
        name: 'Sensor de Temperatura PT100',
        categoryId: categoryMap.get('Instrumentação'),
        unit: 'unidade',
        minStock: 5,
        maxStock: 15,
        currentStock: 8,
        location: 'E1-01',
      },
      {
        code: 'CON-001',
        name: 'Luva de Proteção',
        categoryId: categoryMap.get('Consumíveis'),
        unit: 'par',
        minStock: 50,
        maxStock: 200,
        currentStock: 120,
        location: 'F1-01',
      },
      {
        code: 'CON-002',
        name: 'Óleo Lubrificante ISO 68',
        categoryId: categoryMap.get('Consumíveis'),
        unit: 'litro',
        minStock: 20,
        maxStock: 100,
        currentStock: 45,
        location: 'F1-02',
      },
    ]

    for (const part of parts) {
      const existing = await Part.findBy('code', part.code)
      if (!existing) {
        await Part.create({
          id: randomUUID(),
          code: part.code,
          name: part.name,
          categoryId: part.categoryId,
          unit: part.unit,
          minStock: part.minStock,
          maxStock: part.maxStock,
          currentStock: part.currentStock,
          location: part.location,
          isActive: true,
        })
      }
    }
  }
}