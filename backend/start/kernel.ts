import router from '@adonisjs/core/services/router'

/**
 * Global middleware: applied to every request
 */
router.use([
  () => import('@adonisjs/core/bodyparser_middleware'),
  () => import('@adonisjs/session/session_middleware'),
])

/**
 * Named middleware: applied to specific routes
 */
router.named({
  auth: () => import('#middleware/auth_middleware'),
  rbac: () => import('#middleware/rbac_middleware'),
})