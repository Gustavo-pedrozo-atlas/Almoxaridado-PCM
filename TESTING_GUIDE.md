# Guia de Testes - Sistema de Login Almoxarifado PCM

## Visão Geral

Este documento descreve como testar o sistema de login após as correções aplicadas usando TDD (Test Driven Development).

## Correções Aplicadas

### Backend (Node.js/AdonisJS)

1. **Validação de campos obrigatórios**
   - Adicionada validação para email e senha
   - Retorna erro 400 (Bad Request) quando campos estão faltando

2. **Token de atualização (refreshToken)**
   - Adicionado refreshToken na resposta de login
   - Compatível com o esperado pelo frontend Flutter

3. **Tratamento de erros**
   - Melhorado o tratamento de erros no login
   - Mensagens de erro mais claras

### Testes Criados

#### Backend Tests
- `backend/tests/functional/auth/login.spec.ts` - Testes funcionais do login
- `backend/tests/unit/user_model.spec.ts` - Testes do modelo User
- `backend/tests/unit/auth_controller.spec.ts` - Testes do controller de autenticação

#### Frontend Tests
- `frontend/test/auth_provider_test.dart` - Testes do AuthProvider e ApiService

## Como Executar os Testes

### Backend

```bash
# Navegue até a pasta backend
cd backend

# Execute todos os testes
npm test

# Execute testes com coverage
npm run test:coverage

# Execute testes específicos (quando configurado)
npm run test:e2e
```

### Frontend

```bash
# Navegue até a pasta frontend
cd frontend

# Execute os testes
flutter test

# Execute testes com coverage
flutter test --coverage
```

## Teste Manual do Login

### 1. Preparação do Ambiente

#### Backend
```bash
# Instalar dependências
cd backend
npm install

# Configurar variáveis de ambiente
cp .env.example .env
# Edite .env com suas configurações de banco de dados

# Rodar migrations
node ace migration:run

# Iniciar servidor de desenvolvimento
npm run dev
```

O backend estará disponível em `http://localhost:3334`

#### Frontend
```bash
# Instalar dependências
cd frontend
flutter pub get

# Executar aplicativo web
flutter run -d chrome

# Ou executar em dispositivo móvel
flutter run
```

### 2. Teste de Login via API (Postman/Insomnia)

#### Endpoint: POST /auth/login

**Requisição:**
```json
{
  "email": "admin@example.com",
  "password": "password123"
}
```

**Respostas Esperadas:**

1. **Sucesso (200 OK):**
```json
{
  "message": "Login realizado com sucesso",
  "data": {
    "user": {
      "id": "uuid",
      "name": "Admin User",
      "email": "admin@example.com",
      "role": "admin",
      "avatarUrl": null
    },
    "token": "base64encodedtoken",
    "refreshToken": "base64encodedrefreshtoken",
    "expiresIn": "15m"
  }
}
```

2. **Usuário não encontrado (401 Unauthorized):**
```json
{
  "message": "Credenciais inválidas"
}
```

3. **Usuário inativo (403 Forbidden):**
```json
{
  "message": "Usuário inativo. Contate o administrador."
}
```

4. **Usuário bloqueado (429 Too Many Requests):**
```json
{
  "message": "Usuário bloqueado por X minutos devido a múltiplas tentativas falhas."
}
```

5. **Campos obrigatórios (400 Bad Request):**
```json
{
  "message": "Email e senha são obrigatórios"
}
```

### 3. Criar Usuário de Teste

Para criar um usuário de teste manualmente no banco de dados:

```sql
-- Conecte-se ao banco de dados PostgreSQL
INSERT INTO users (name, email, password, role, is_active, failed_attempts, locked_until, created_at, updated_at) 
VALUES (
  'Test User',
  'test@example.com',
  '$scrypt$...', -- Senha hash (use o endpoint de cadastro ou hash manualmente)
  'admin',
  true,
  0,
  null,
  NOW(),
  NOW()
);
```

### 4. Teste de Fluxo Completo

1. **Login com credenciais válidas**
   - Deve retornar token e refreshToken
   - Deve resetar failedAttempts para 0
   - Deve remover lockedUntil

2. **Login com credenciais inválidas**
   - Deve incrementar failedAttempts
   - Após 5 tentativas, deve bloquear usuário por 15 minutos

3. **Login com usuário inativo**
   - Deve retornar erro 403

4. **Login com usuário deletado**
   - Deve retornar erro 401 (como se não existisse)

5. **Login com usuário bloqueado**
   - Deve retornar erro 429 com tempo restante

### 5. Teste no Frontend Flutter

1. **Inicie o backend** em `http://localhost:3334`

2. **Configure a API** no frontend:
   - O frontend deve apontar para `http://localhost:3334`
   - Verifique `frontend/lib/config/api_config.dart`

3. **Execute o frontend**:
   ```bash
   flutter run -d chrome --dart-define=API_URL=http://localhost:3334
   ```

4. **Teste o login**:
   - Insira email e senha válidos
   - Clique em "ENTRAR"
   - Deve redirecionar para a dashboard
   - Deve mostrar toast de sucesso

5. **Teste erros**:
   - Email/senha inválidos → Toast de erro
   - Campos vazios → Validação de formulário
   - Servidor indisponível → Toast de erro de conexão

## Casos de Teste Específicos

### Caso 1: Login Bem-Sucedido
- **Entrada:** email válido, senha correta
- **Esperado:** Redirecionamento, toast de sucesso, token armazenado

### Caso 2: Senha Incorreta
- **Entrada:** email válido, senha errada
- **Esperado:** Mensagem de erro, incremento de tentativas

### Caso 3: Usuário Bloqueado
- **Entrada:** 5 tentativas falhas, depois tentativa válida
- **Esperado:** Mensagem de bloqueio por 15 minutos

### Caso 4: Campos Vazios
- **Entrada:** email ou senha vazios
- **Esperado:** Validação do formulário, mensagem de erro

### Caso 5: Usuário Inativo
- **Entrada:** email de usuário com isActive=false
- **Esperado:** Mensagem "Usuário inativo. Contate o administrador."

## Validação de Segurança

### 1. Tokens
- Os tokens devem ser armazenados de forma segura
- O refreshToken deve permitir renovar o acesso
- Tokens expirados devem ser tratados

### 2. Rate Limiting
- Após 5 tentativas falhas, usuário é bloqueado
- Bloqueio dura 15 minutos
- Mensagem deve informar tempo restante

### 3. Mensagens de Erro
- Não devem vazar informações sensíveis
- "Credenciais inválidas" para usuário não encontrado
- Não diferenciar "usuário não existe" de "senha errada"

## Solução de Problemas

### Backend não inicia
- Verifique se o PostgreSQL está rodando
- Confirme as credenciais no .env
- Execute `node ace migration:run`

### Frontend não conecta
- Verifique se o backend está rodando na porta 3334
- Confira a URL no api_config.dart
- Verifique CORS no backend

### Testes falham
- Certifique-se de que o banco de dados de teste está configurado
- Verifique se as migrations foram executadas
- Limpe o cache: `npm cache clean --force` (backend)

## Próximos Passos

1. **Implementar JWT real** - Substituir base64 por JWT adequado
2. **Adicionar refresh token endpoint** - Implementar rotação de tokens
3. **Melhorar segurança** - Adicionar rate limiting por IP
4. **Logs de auditoria** - Registrar tentativas de login
5. **Testes E2E** - Implementar testes de integração completa

## Contato

Para dúvidas ou problemas, entre em contato com a equipe de desenvolvimento.