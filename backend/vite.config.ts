import { defineConfig } from 'vite'

const plugins = []

try {
  const adonisVite = await import('@adonisjs/vite/client')
  if (adonisVite?.default) {
    plugins.push(
      adonisVite.default({
        entrypoints: ['resources/css/app.css', 'resources/js/app.js'],
        reload: ['resources/views/**/*.edge'],
      })
    )
  }
} catch {
  // @adonisjs/vite is optional for backend-only development.
}

export default defineConfig({
  plugins,
  server: {
    watch: {
      ignored: ['**/storage/**', '**/tmp/**'],
    },
  },
})
