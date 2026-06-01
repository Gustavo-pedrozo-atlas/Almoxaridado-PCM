# 🏭 Sistema Almoxarifado PCM

Sistema de gestão de almoxarifado enterprise desenvolvido com **AdonisJS**, **Flutter Web** e **PostgreSQL**.

---

## 🚀 Início Rápido

### Pré-requisitos
- **Node.js** 20+ (https://nodejs.org/)
- **Flutter** 3.x (https://docs.flutter.dev/get-started/install)
- **PostgreSQL** 14+ ou **Docker**

### Instalação e Execução (Windows)

1. **Instalar dependências:**
   ```bash
   install_dependencies.bat
   ```

2. **Iniciar o sistema:**
   ```bash
   start_system.bat
   ```

### Instalação e Execução (Linux/Mac)

1. **Instalar dependências:**
   ```bash
   chmod +x install_dependencies.sh
   ./install_dependencies.sh
   ```

2. **Iniciar o sistema:**
   ```bash
   chmod +x start_system.sh
   ./start_system.sh
   ```

### Acesso
- **Frontend**: http://localhost:8080
- **Backend**: http://localhost:3333
- **Login padrão**: `admin@pcm.com.br` / `admin123`

---

## 📋 Funcionalidades

### ✅ Cadastro de Peças (Parts)
- Listar peças em grid responsivo
- Cadastrar, editar e excluir peças
- Busca por nome/descrição
- Filtros por estoque crítico/mínimo
- Indicadores visuais de estoque

### ✅ Movimentações (Movements)
- Registrar entradas e saídas
- Aprovar/cancelar movimentações
- Histórico completo
- Filtros por tipo e status

### ✅ Relatórios (Reports)
- Dashboard com indicadores
- Relatório de estoque
- Relatório de movimentações
- Exportação CSV

### ✅ Gestão de Usuários (Users)
- Cadastro de usuários
- Controle de funções (Admin, User, Viewer)
- Exclusão de usuários

---

## 🏗️ Arquitetura

```
Sistema novo versão final/
├── backend/                    # API AdonisJS 6
│   ├── bin/server.ts          # Servidor principal AdonisJS
│   ├── ace.js                 # CLI do AdonisJS
│   ├── adonisrc.ts            # Configuração do AdonisJS
│   ├── config/                # Configurações (database, auth, cors)
│   ├── app/                   # Controllers, Models, Middleware
│   ├── database/              # Migrations, Seeders
│   ├── start/                 # Rotas e inicialização
│   └── .env.example           # Exemplo de variáveis de ambiente
│
├── frontend/                   # Aplicação Flutter Web
│   └── lib/
│       ├── config/
│       │   └── api_config.dart    # URL da API configurável
│       ├── services/
│       │   ├── api_service.dart   # Cliente HTTP
│       │   ├── auth_provider.dart # Autenticação
│       │   ├── parts_service.dart # Peças
│       │   ├── movements_service.dart # Movimentações
│       │   ├── reports_service.dart   # Relatórios
│       │   ├── users_service.dart     # Usuários
│       │   └── service_locator.dart   # Centralizador
│       └── screens/
│           ├── login_screen.dart      # Login
│           ├── parts_screen.dart      # Peças
│           ├── movements_screen.dart  # Movimentações
│           ├── reports_screen.dart    # Relatórios
│           └── users_screen.dart      # Usuários
│
├── start_system.bat           # Iniciar sistema (Windows)
├── start_system.sh            # Iniciar sistema (Linux/Mac)
├── install_dependencies.bat   # Instalar dependências (Windows)
├── CONFIGURACAO_PORTAS.md     # Configuração de portas
└── INTEGRACAO_FRONTEND_BACKEND.md # Guia de integração
```

---

## ⚙️ Configuração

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
// URL configurável via --dart-define=API_URL=<url>
class ApiConfig {
  static const String _baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://localhost:3333',
  );
}
```

---

## 🧪 Testes

### Testar API manualmente
```bash
# Login
curl -X POST http://localhost:3333/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@pcm.com.br","password":"admin123"}'

# Listar peças (requer token)
curl http://localhost:3333/parts \
  -H "Authorization: Bearer <token>"
```

### Testar com Postman
1. Importar collection (disponível em `docs/`)
2. Configurar variável `baseUrl` para `http://localhost:3333`
3. Executar login para obter token
4. Testar endpoints protegidos

---

## 📚 Documentação

- **CONFIGURACAO_PORTAS.md** - Como configurar portas dinâmicas
- **INTEGRACAO_FRONTEND_BACKEND.md** - Guia completo de integração
- **docs/DATABASE_SCHEMA.md** - Esquema do banco de dados

---

## 🛠️ Tecnologias

### Backend
- **Node.js** 20+
- **AdonisJS 6** - Framework principal
- **Lucid ORM** - ORM para banco de dados
- **PostgreSQL** - Banco de dados
- **JWT** - Autenticação
- **bcrypt** - Hash de senhas
- **CORS** - Cross-origin requests

### Frontend
- **Flutter** 3.x
- **Dart** - Linguagem
- **http** - Cliente HTTP
- **fluttertoast** - Notificações
- **shared_preferences** - Persistência local

---

## 👥 Usuários Padrão

| Email | Senha | Função |
|-------|-------|--------|
| admin@pcm.com.br | admin123 | Administrador |
| joao@pcm.com.br | user123 | Usuário |
| maria@pcm.com.br | user123 | Usuário |
| viewer@pcm.com.br | viewer123 | Visualizador |

---

## 🔄 Próximas Funcionalidades

- [ ] Upload de arquivos/anexos
- [ ] Notificações em tempo real
- [ ] Exportação de relatórios em PDF/Excel
- [ ] Gráficos avançados com fl_chart
- [ ] Modo offline com cache
- [ ] Impressão de etiquetas
- [ ] Códigos de barras/QR Code
- [ ] Integração com outros sistemas

---

## 📝 Licença

MIT - Ver arquivo LICENSE para detalhes.

---

## 🤝 Contribuição

1. Faça um fork do projeto
2. Crie uma branch para sua feature (`git checkout -b feature/AmazingFeature`)
3. Commit suas mudanças (`git commit -m 'Add some AmazingFeature'`)
4. Push para a branch (`git push origin feature/AmazingFeature`)
5. Abra um Pull Request

---

## 📞 Suporte

Para dúvidas e suporte, abra uma issue no repositório ou entre em contato com a equipe PCM.

---

**Desenvolvido por PCM Team** © 2026