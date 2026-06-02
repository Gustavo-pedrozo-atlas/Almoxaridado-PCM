import router from '@adonisjs/core/services/router'

// Health check route
router.get('/health', async () => {
  console.log('Health check called')
  return { status: 'ok', timestamp: new Date().toISOString() }
})

const AuthController = () => import('#controllers/auth_controller')
const UsersController = () => import('#controllers/users_controller')
const PartsController = () => import('#controllers/parts_controller')
const MovementsController = () => import('#controllers/movements_controller')
const ReportsController = () => import('#controllers/reports_controller')

// Public routes
router.post('/auth/login', [AuthController, 'login'])
router.post('/auth/refresh', [AuthController, 'refreshToken'])

// Protected routes - all routes below require authentication
router.group(() => {
  // Auth routes
  router.post('/auth/logout', [AuthController, 'logout'])
  router.get('/auth/me', [AuthController, 'me'])

  // Users routes (admin only)
  router.get('/users', [UsersController, 'index'])
  router.post('/users', [UsersController, 'store'])
  router.get('/users/:id', [UsersController, 'show'])
  router.put('/users/:id', [UsersController, 'update'])
  router.delete('/users/:id', [UsersController, 'destroy'])
  router.put('/users/:id/password', [UsersController, 'updatePassword'])

  // Parts routes
  router.get('/parts', [PartsController, 'index'])
  router.post('/parts', [PartsController, 'store'])
  router.get('/parts/:id', [PartsController, 'show'])
  router.put('/parts/:id', [PartsController, 'update'])
  router.delete('/parts/:id', [PartsController, 'destroy'])
  router.get('/parts/category/:categoryId', [PartsController, 'byCategory'])
  router.get('/parts/stock/critical', [PartsController, 'criticalStock'])
  router.get('/parts/stock/minimum', [PartsController, 'minimumStock'])

  // Movements routes
  router.get('/movements', [MovementsController, 'index'])
  router.post('/movements', [MovementsController, 'store'])
  router.get('/movements/:id', [MovementsController, 'show'])
  router.post('/movements/:id/approve', [MovementsController, 'approve'])
  router.post('/movements/:id/cancel', [MovementsController, 'cancel'])
  router.get('/movements/dashboard/stats', [MovementsController, 'dashboard'])

  // Reports routes
  router.get('/reports/stock', [ReportsController, 'stockReport'])
  router.get('/reports/movements', [ReportsController, 'movementsReport'])
  router.get('/reports/consumption', [ReportsController, 'consumptionReport'])
  router.get('/reports/audit', [ReportsController, 'auditReport'])
  router.get('/reports/dashboard', [ReportsController, 'dashboardReport'])
  router.get('/reports/export/csv', [ReportsController, 'exportCSV'])
}).middleware(async () => {
  const { default: authMiddleware } = await import('#middleware/auth_middleware')
  return new authMiddleware().handle.bind(new authMiddleware())
})