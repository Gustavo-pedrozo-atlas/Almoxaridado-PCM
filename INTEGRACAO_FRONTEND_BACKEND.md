# 📱 Integração Frontend-Backend - Almoxarifado PCM

## ✅ Status da Integração

### Backend (AdonisJS)
- ✅ **API REST completa** com 31 rotas
- ✅ **Autenticação JWT** com refresh token
- ✅ **Controle de acesso por função** (RBAC)
- ✅ **Banco de dados** PostgreSQL configurado
- ✅ **Seeders** com dados iniciais

### Frontend (Flutter)
- ✅ **ApiService** - Cliente HTTP completo
- ✅ **AuthProvider** - Gerenciamento de estado de autenticação
- ✅ **LoginScreen** - Interface de login integrada
- ✅ **Persistência** - Tokens salvos no SharedPreferences

---

## 🚀 Como Testar a Integração

### 1. Iniciar Backend

```bash
cd backend
node ace.js serve
```

O servidor iniciará em `http://localhost:3333`

### 2. Iniciar Frontend

```bash
cd frontend
flutter pub get
flutter run -d chrome  # Para web
# ou
flutter run  # Para dispositivo/emulador
```

### 3. Testar Login

**Credenciais de teste:**
- Email: `admin@pcm.com.br`
- Senha: `admin123`

---

## 📋 Endpoints da API

### Autenticação
- `POST /auth/login` - Login com email e senha
- `POST /auth/refresh` - Atualizar token de acesso
- `POST /auth/logout` - Logout (requer autenticação)
- `GET /auth/me` - Obter perfil do usuário (requer autenticação)

### Usuários (Admin)
- `GET /users` - Listar usuários
- `POST /users` - Criar usuário
- `GET /users/:id` - Obter usuário por ID
- `PUT /users/:id` - Atualizar usuário
- `DELETE /users/:id` - Excluir usuário
- `PUT /users/:id/password` - Atualizar senha

### Peças
- `GET /parts` - Listar peças
- `POST /parts` - Criar peça
- `GET /parts/:id` - Obter peça por ID
- `PUT /parts/:id` - Atualizar peça
- `DELETE /parts/:id` - Excluir peça
- `GET /parts/category/:categoryId` - Listar peças por categoria
- `GET /parts/stock/critical` - Listar peças com estoque crítico
- `GET /parts/stock/minimum` - Listar peças com estoque mínimo

### Movimentações
- `GET /movements` - Listar movimentações
- `POST /movements` - Criar movimentação
- `GET /movements/:id` - Obter movimentação por ID
- `POST /movements/:id/approve` - Aprovar movimentação
- `POST /movements/:id/cancel` - Cancelar movimentação
- `GET /movements/dashboard/stats` - Estatísticas do dashboard

### Relatórios
- `GET /reports/stock` - Relatório de estoque
- `GET /reports/movements` - Relatório de movimentações
- `GET /reports/consumption` - Relatório de consumo
- `GET /reports/audit` - Relatório de auditoria
- `GET /reports/dashboard` - Dados do dashboard
- `GET /reports/export/csv` - Exportar dados em CSV

---

## 🔐 Fluxo de Autenticação

1. **Login**: Usuário envia email e senha
2. **API retorna**: `token` (access token) e `refreshToken`
3. **Frontend salva**: Tokens no SharedPreferences
4. **Requisições**: Inclui `Authorization: Bearer <token>` no header
5. **Token expira**: Usa refresh token para obter novo access token
6. **Logout**: Limpa tokens e encerra sessão

---

## 📦 Estrutura de Respostas

### Login Sucesso
```json
{
  "success": true,
  "token": "jwt_token_aqui",
  "refreshToken": "refresh_token_aqui",
  "user": {
    "id": "uuid",
    "name": "Nome do Usuário",
    "email": "email@exemplo.com",
    "role": "admin"
  }
}
```

### Erro de Autenticação
```json
{
  "success": false,
  "error": "Credenciais inválidas"
}
```

---

## 🔧 Configuração

### Backend (.env)
```env
PORT=3333
HOST=0.0.0.0
APP_KEY=sua_app_key_aqui
DB_HOST=localhost
DB_PORT=5432
DB_USER=postgres
DB_PASSWORD=sua_senha
DB_DATABASE=almoxarifado_pcm
```

### Frontend (api_service.dart)
```dart
static const String _baseUrl = 'http://localhost:3333';
```

**Para produção, alterar para:**
```dart
static const String _baseUrl = 'https://api.seudominio.com';
```

---

## 🐛 Solução de Problemas

### Backend não inicia na porta 3333
- Verifique se há outro processo usando a porta
- Execute `netstat -ano | findstr :3333` para identificar
- Mate o processo ou altere a porta no `.env`

### Erro de conexão no Flutter
- Verifique se o backend está rodando
- No Android emulator, use `http://10.0.2.2:3333` em vez de localhost
- No dispositivo físico, use o IP da máquina (ex: `http://192.168.1.100:3333`)

### Tokens expirados
- O AuthProvider automaticamente tenta refresh
- Se falhar, redireciona para login
- Tokens são salvos no SharedPreferences para persistência

---

## 📱 Próximos Passos

1. **Implementar telas restantes**:
   - PartsScreen - Gerenciar peças
   - MovementsScreen - Gerenciar movimentações
   - ReportsScreen - Visualizar relatórios
   - UsersScreen - Gerenciar usuários (admin)

2. **Adicionar mais funcionalidades**:
   - Cache de dados com Hive
   - Upload de arquivos
   - Notificações push
   - Modo offline

3. **Melhorar UX**:
   - Loading states
   - Error handling
   - Validação de formulários
   - Pull to refresh

---

## 📞 Suporte

**Usuários de teste:**
| Email | Senha | Função |
|-------|-------|--------|
| admin@pcm.com.br | admin123 | Admin |
| joao@pcm.com.br | user123 | User |
| maria@pcm.com.br | user123 | User |
| viewer@pcm.com.br | viewer123 | Viewer |

**Status**: Integração Frontend-Backend ✅ Concluída  
**Próxima Etapa**: Implementar telas restantes do Flutter