import { defineConfig } from '@adonisjs/cors'

/**
 * Configuration options to configure the CORS middleware.
 * Permite múltiplas origens para desenvolvimento Flutter Web.
 */
const corsConfig = defineConfig({
  enabled: true,
  // Permite todas as origens em desenvolvimento (seguro para localhost)
  origin: ['*'],
  // Em produção, substitua por origens específicas:
  // origin: ['https://seuapp.com', 'https://admin.seuapp.com'],
  
  methods: ['GET', 'HEAD', 'POST', 'PUT', 'DELETE', 'PATCH', 'OPTIONS'],
  headers: [
    'Content-Type', 
    'Authorization', 
    'X-Requested-With', 
    'Accept', 
    'Origin',
    'Access-Control-Request-Method',
    'Access-Control-Request-Headers'
  ],
  exposeHeaders: ['Content-Length', 'X-Request-Id', 'Authorization'],
  credentials: true,
  maxAge: 86400, // 24 hours
})

export default corsConfig
