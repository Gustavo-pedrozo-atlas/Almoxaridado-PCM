/// Configuração do modo de execução do aplicativo
/// 
/// Este arquivo gerencia se o app está em modo de produção (API real)
/// ou modo de preview (dados mockados para desenvolvimento visual).
/// 
/// **MODO PRODUCTION (padrão):**
/// - Usa API real do backend AdonisJS
/// - Requer PostgreSQL rodando
/// - Requer backend rodando
/// - Plugins nativos são usados normalmente
/// 
/// **MODO WEB_PREVIEW:**
/// - Usa dados mockados
/// - Não requer backend
/// - Não requer PostgreSQL
/// - Plugins nativos são substituídos por versões web
/// - Ideal para desenvolvimento visual em computadores sem Developer Mode
library;

class AppMode {
  /// Modo de execução atual
  /// Altere esta constante para mudar entre production e web_preview
  static const String _currentMode = 'production'; // ou 'web_preview'

  /// Verifica se está em mode de preview web
  static bool get isWebPreview => _currentMode == 'web_preview';

  /// Verifica se está em modo de produção
  static bool get isProduction => _currentMode == 'production';

  /// URL da API (apenas para production)
  static String get apiUrl {
    if (isWebPreview) {
      return 'http://localhost:0000'; // Não usado no preview
    }
    return 'http://localhost:59835'; // URL do backend
  }

  /// Mensagem de debug do modo atual
  static String get modeDescription {
    if (isWebPreview) {
      return 'MODO WEB PREVIEW - Dados mockados, sem backend necessário';
    }
    return 'MODO PRODUCTION - API real, backend necessário';
  }

  /// Imprime informações do mode no console
  static void debugPrint() {
    print('=====================================');
    print('  Almoxarifado PCM - App Mode');
    print('=====================================');
    print('  Mode: ${isWebPreview ? "WEB PREVIEW" : "PRODUCTION"}');
    print('  API URL: ${isWebPreview ? "N/A (mocked)" : apiUrl}');
    print('  Backend Required: ${!isWebPreview}');
    print('  Native Plugins: ${!isWebPreview}');
    print('  Description: $modeDescription');
    print('=====================================');
  }
}