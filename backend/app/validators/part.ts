import vine from '@vinejs/vine'

/**
 * Validator for creating a new part
 */
export const createPartValidator = vine.compile(
  vine.object({
    code: vine.string().trim().minLength(3).maxLength(50),
    name: vine.string().trim().minLength(3).maxLength(200),
    categoryId: vine.string().uuid().optional(),
    description: vine.string().trim().maxLength(1000).optional(),
    unit: vine.string().trim().minLength(2).maxLength(20),
    location: vine.string().trim().maxLength(100).optional(),
    minStock: vine.number().positive().optional(),
    maxStock: vine.number().positive().optional(),
    manufacturer: vine.string().trim().maxLength(200).optional(),
  })
)

/**
 * Validator for updating a part
 */
export const updatePartValidator = vine.compile(
  vine.object({
    name: vine.string().trim().minLength(3).maxLength(200).optional(),
    categoryId: vine.string().uuid().optional(),
    description: vine.string().trim().maxLength(1000).optional(),
    unit: vine.string().trim().minLength(2).maxLength(20).optional(),
    location: vine.string().trim().maxLength(100).optional(),
    minStock: vine.number().positive().optional(),
    maxStock: vine.number().positive().optional(),
    manufacturer: vine.string().trim().maxLength(200).optional(),
  })
)