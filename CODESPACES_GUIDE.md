# 🚀 Guia de Uso - GitHub Codespaces

## Visão Geral

Este projeto está configurado para rodar no **GitHub Codespaces**, permitindo desenvolvimento completo diretamente no navegador, sem necessidade de instalar nada localmente.

---

## 🎯 Como Iniciar no Codespaces

### Opção 1: Abrir no Codespaces (Recomendado)

1. **Acesse o repositório no GitHub**
2. **Clique no botão verde "Code"**
3. **Selecione a aba "Codespaces"**
4. **Clique em "Create codespace on main"**
5. **Aguarde a inicialização** (pode levar 2-3 minutos na primeira vez)

### Opção 2: Script Automático

Após abrir o Codespace, execute:

```bash
./start_codespace.sh
```

---

## 🔧 O Que Acontece Automaticamente

Quando você abre um Codespace:

1. **Container é criado** com:
   - Node.js 20
   - Flutter 3.24
   - Docker
   - VS Code extensions

2. **Dependências são instaladas**:
   - Backend: `npm install`
   - Frontend: `flutter pub get`

3. **PostgreSQL é iniciado** via Docker

4. **Portas são abertas automaticamente**:
   - 59835 → Backend AdonisJS
   - 8080 → Frontend Flutter Web
   - 5432 → PostgreSQL

---

## 🌐 Acessando o Sistema

Após a inicialização, você verá mensagens como:

```
📱 Frontend: https://seu-usuario-almoxarifado-8080.app.github.dev
🔌 Backend: https://seu-usuario-almoxarifado-59835.app.github.dev
```

**Clique nestes links para acessar o sistema!**

---

## 👤 Usuário de Teste

- **Email:** `admin@pcm.com.br`
- **Senha:** `admin123`

---

## 🛠️ Comandos Úteis no Codespaces

### Backend

```bash
# Iniciar backend
cd backend
npm run dev

# Executar migrations
npm run migrate

# Executar seeders
npm run seed

# Ver logs
tail -f backend/logs/app.log
```

### Frontend

```bash
# Iniciar frontend web
cd frontend
flutter run -d web-server --web-port=8080 --web-hostname=0.0.0.0

# Hot reload (pressione 'r' no terminal)
# Hot restart (pressione 'R' no terminal)
```

### Banco de Dados

```bash
# Ver status do PostgreSQL
docker ps

# Acessar banco de dados
docker exec -it postgres psql -U postgres -d almoxarifado_pcm

# Ver logs do PostgreSQL
docker logs postgres
```

---

## 📁 Estrutura do Projeto

```
almoxarifado-pcm/
├── .devcontainer/          # Configuração do Codespace
│   └── devcontainer.json   # Container definition
├── .github/
│   └── workflows/          # GitHub Actions
├── backend/                # API AdonisJS
│   ├── app/
│   │   ├── controllers/    # Controladores
│   │   ├── models/         # Modelos
│   │   └── middleware/     # Middleware
│   ├── config/             # Configurações
│   ├── database/           # Migrations e seeders
│   └── start/              # Rotas e kernel
├── frontend/               # Aplicação Flutter Web
│   └── lib/
│       ├── screens/        # Telas
│       ├── services/       # Serviços
│       └── widgets/        # Componentes
├── docker-compose.yml      # PostgreSQL
├── start_codespace.sh      # Script de inicialização
└── README.md               # Documentação principal
```

---

## 🔍 Solução de Problemas

### O Codespace não inicia

1. **Atualize a página** (F5)
2. **Recrie o Codespace:**
   - Vá em "Codespaces" no GitHub
   - Delete o Codespace atual
   - Crie um novo

### Backend não responde

```bash
# Verifique se está rodando
ps aux | grep node

# Reinicie o backend
cd backend
npm run dev
```

### Frontend não carrega

```bash
# Limpe o cache do Flutter
cd frontend
flutter clean
flutter pub get

# Reinicie o frontend
flutter run -d web-server --web-port=8080 --web-hostname=0.0.0.0
```

### PostgreSQL não conecta

```bash
# Reinicie o container
docker-compose restart postgres

# Verifique logs
docker logs postgres
```

---

## 💡 Dicas Importantes

1. **O Codespace é temporário** - Salve seu trabalho no Git regularmente
2. **Recursos limitados** - O plano gratuito tem 60 horas/mês
3. **Portas públicas** - As portas 59835 e 8080 são acessíveis publicamente
4. **Dados persistentes** - O PostgreSQL usa volumes Docker, os dados persistem entre sessões

---

## 📞 Suporte

- **Documentação principal:** `README.md`
- **Issues:** Abra uma issue no GitHub
- **GitHub Codespaces docs:** https://docs.github.com/pt/codespaces

---

**🎉 Pronto para desenvolver! Abra seu Codespace e comece a codar!**