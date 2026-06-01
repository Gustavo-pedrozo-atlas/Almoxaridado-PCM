import env from '#start/env'
import { defineConfig, targets } from '@adonisjs/logger'

const loggerConfig = defineConfig({
  default: 'app',

  loggers: {
    app: {
      enabled: true,
      level: env.get('LOG_LEVEL', 'info'),
      transport: targets.pretty({
        colorize: true,
        translateTime: 'SYS:standard',
        ignore: 'pid,hostname',
      }),
    },
  },
})

export default loggerConfig