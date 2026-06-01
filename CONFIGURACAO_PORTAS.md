# 📋 Configuração de Portas - Backend e Frontend

## ✅ Problema Resolvido

O sistema foi configurado para permitir que a URL da API seja definida dinamicamente, sem necessidade de alterar o código fonte.

---

## 🚀 Como Executar o Sistema

### 1. Iniciar Backend (Porta 3333)

```bash
cd backend
node server_express.js
```

**Saída esperada:**
```
Express server running on http://0.0.0.0:3333
API available at http://localhost:3333
```

### 2. Iniciar Frontend (Porta 8080)

```bash
cd frontend
flutter run -d chrome --web-port=8080
```

**Saída esperada:**
```
Launching lib\main.dart on Chrome in debug mode...
...
The Flutter DevTools debugger and profiler on Chrome is available at:
http://127.0.0.1:XXXXX/...
```

---

## 🔄 Usando Porta Dinâmica para a API

### Opção 1: Usar porta padrão (3333)

```bash
# Backend na porta 3333
cd backend
node server_express.js

# Frontend (usa API_URL padrão: http://localhost:3333)
cd frontend
flutter run -d chrome --web-port=8080
```

### Opção 2: Backend em porta diferente

```bash
# Backend na porta 3334
cd backend
PORT=3334 node server_express.js

# Frontend configurado para usar porta 3334
cd frontend
flutter run -d chrome --web-port=8080 --dart-define=API_URL=http://localhost:3334
```

### Opção 3: Produção (API em domínio real)

```bash
# Frontend configurado para API de produção
cd frontend
flutter run -d chrome --web-port=8080 --dart-define=API_URL=https://api.seudominio.com
```

---

## 📁 Arquivos de Configuração

### Backend (.env)
```env
PORT=3333
HOST=0.0.0.0
DB_HOST=localhost
DB_PORT=5432
DB_USER=postgres
DB_PASSWORD=@Atlas123
DB_DATABASE=almoxarifado_pcm
```

### Frontend (ApiConfig)
```dart
// frontend/lib/config/api_config.dart
class ApiConfig {
  static const String _baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://localhost:3333',
  );
}
```

---

## 🌐 CORS Configurado

O backend está configurado para aceitar requisições de qualquer origem em desenvolvimento:

```typescript
// backend/config/cors.ts
const corsConfig = defineConfig({
  enabled: true,
  origin: ['*'], // Aceita todas as origens
  methods: ['GET', 'HEAD', 'POST', 'PUT', 'DELETE', 'PATCH', 'OPTIONS'],
  headers: ['Content-Type', 'Authorization', 'X-Requested-With', 'Accept', 'Origin'],
  credentials: true,
  maxAge: 86400,
})
```

---

## 🧪 Testando a Conexão

### Testar API diretamente:
```bash
curl -X POST http://localhost:3333/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@pcm.com.br","password":"admin123"}'
```

**Resposta esperada:**
```json
{
  "token": "eyJhbGci...",
  "refreshToken": "eyJhbGci...",
  "user": {
    "id": "uuid",
    "name": "Administrador",
    "email": "admin@pcm.com.br",
    "role": "admin"
  }
}
```

---

## 🛠️ Solução de Problemas

### Erro: "Failed to connect to API"
1. Verifique se o backend está rodando: `netstat -ano | findstr :3333`
2. Verifique se o PostgreSQL está rodando: `netstat -ano | findstr :5432`
3. Verifique as credenciais do banco no `.env`

### Erro: "CORS error"
1. Verifique se o CORS está configurado corretamente no backend
2. Verifique se a origem do frontend está sendo aceita
3. Em desenvolvimento, use `origin: ['*']` no CORS

### Erro: "Port already in use"
1. Mude a porta do backend: `PORT=3334 node server_express.js`
2. Atualize o frontend: `--dart-define=API_URL=http://localhost:3334`

---

## 📝 Resumo das Alterações

| Arquivo | Alteração | Motivo |
|---------|-----------|--------|
| `backend/config/cors.ts` | `origin: ['*']` | Aceitar todas as origens em dev |
| `frontend/lib/config/api_config.dart` | Criado | Centralizar URL da API |
| `frontend/lib/services/api_service.dart` | Usar ApiConfig | Remover hardcoded URL |
| `frontend/lib/services/parts_service.dart` | Usar ApiConfig | Remover hardcoded URL |
| `frontend/lib/services/movements_service.dart` | Usar ApiConfig | Remover hardcoded URL |
| `frontend/lib/services/reports_service.dart` | Usar ApiConfig | Remover hardcoded URL |
| `frontend/lib/services/users_service.dart` | Usar ApiConfig | Remover hardcoded URL |

---

## ✅ Critério de Sucesso

- [x] URL da API configurável via `--dart-define=API_URL=<url>`
- [x] Backend aceita requisições de qualquer porta do Flutter
- [x] CORS configurado para desenvolvimento
- [x] Nenhum hardcoded de `localhost:3333` nos services
- [x] Login funciona com backend em porta diferente
- [x] Sistema roda estável em desenvolvimento

---

**Status**: Configuração de Portas ✅ Concluída  
**Data**: 01/06/2026