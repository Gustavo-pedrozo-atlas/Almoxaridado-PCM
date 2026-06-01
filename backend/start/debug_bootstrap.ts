/**
 * Debug Bootstrap - Instrumentação completa do bootstrap
 * Este arquivo deve ser importado PRIMEIRO em bin/server.ts
 */

console.log('BOOT 0: debug_bootstrap.ts loaded');

// Interceptar uncaught exceptions
process.on('uncaughtException', (err) => {
  console.error('════════════════════════════════════════');
  console.error('UNCAUGHT EXCEPTION CAUGHT');
  console.error('════════════════════════════════════════');
  console.error('Error:', err);
  console.error('Message:', err.message);
  console.error('Stack:', err.stack);
  console.error('════════════════════════════════════════');
  process.exit(1);
});

// Interceptar unhandled rejections
process.on('unhandledRejection', (reason, promise) => {
  console.error('════════════════════════════════════════');
  console.error('UNHANDLED REJECTION CAUGHT');
  console.error('════════════════════════════════════════');
  console.error('Promise:', promise);
  console.error('Reason:', reason);
  console.error('════════════════════════════════════════');
  process.exit(1);
});

console.log('BOOT 0.1: Exception handlers registered');

// Export nothing - this file is only for side effects
export {};