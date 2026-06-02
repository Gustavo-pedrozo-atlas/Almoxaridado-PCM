/*
|--------------------------------------------------------------------------
| HTTP server entrypoint
|--------------------------------------------------------------------------
|
| The "server.ts" file is the entrypoint for starting the AdonisJS HTTP
| server. Either you can run this file directly or use the "serve"
| command to run this file and monitor file changes
|
*/

console.log('BOOT 0: Loading debug_bootstrap...');
await import('#start/debug_bootstrap')
console.log('BOOT 1: bin/server.ts started');

await import('reflect-metadata')
console.log('BOOT 2: reflect-metadata loaded');

const { Ignitor, prettyPrintError } = await import('@adonisjs/core')
console.log('BOOT 3: @adonisjs/core loaded');

/**
 * URL to the application root. AdonisJS need it to resolve
 * paths to file and directories for scaffolding commands
 */
const APP_ROOT = new URL('../', import.meta.url)
console.log('BOOT 4: APP_ROOT defined:', APP_ROOT.href);

/**
 * The importer is used to import files in context of the
 * application.
 */
const IMPORTER = (filePath: string) => {
  console.log('BOOT IMPORTER:', filePath);
  if (filePath.startsWith('./') || filePath.startsWith('../')) {
    return import(new URL(filePath, APP_ROOT).href)
  }
  return import(filePath)
}

console.log('BOOT 5: Creating Ignitor...');

new Ignitor(APP_ROOT, { importer: IMPORTER })
  .tap((app) => {
    console.log('BOOT 6: Ignitor tap called');
    app.booting(async () => {
      console.log('BOOT 7: App booting, loading env...');
      await import('#start/env')
      console.log('BOOT 8: Env loaded');
    })
    app.listen('SIGTERM', () => {
      console.log('BOOT SIGTERM received');
      app.terminate()
    })
    app.listenIf(app.managedByPm2, 'SIGINT', () => {
      console.log('BOOT SIGINT received');
      app.terminate()
    })
  })
  .httpServer()
  .start()
  .then(() => {
    console.log('BOOT 9: HTTP server started successfully');
  })
  .catch((error) => {
    console.error('BOOT ERROR:', error);
    process.exitCode = 1
    prettyPrintError(error)
  })

console.log('BOOT 10: Server initialization complete');
