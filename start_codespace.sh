#!/bin/bash

# Script de inicialização para GitHub Codespaces
# Este script inicia tanto o backend quanto o frontend automaticamente

echo "🚀 Iniciando Almoxarifado PCM no GitHub Codespaces..."

# Verificar se está em um Codespace
if [ -z "$CODESPACE_NAME" ]; then
    echo "⚠️  Este script deve ser executado em um GitHub Codespace"
    echo "📖 Para mais informações, veja: https://docs.github.com/pt/codespaces"
    exit 1
fi

echo "✅ Executando no Codespace: $CODESPACE_NAME"

# Iniciar PostgreSQL
echo "🐘 Iniciando PostgreSQL..."
docker-compose up -d postgres

# Aguardar PostgreSQL estar pronto
echo "⏳ Aguardando PostgreSQL iniciar..."
sleep 5

# Configurar backend
echo "🔧 Configurando backend..."
cd backend

# Instalar dependências se necessário
if [ ! -d "node_modules" ]; then
    npm install
fi

# Executar migrations
echo "📊 Executing migrations..."
npx prisma migrate deploy || npm run migrate

# Executar seeders
echo "🌱 Executing seeders..."
npm run seed

# Iniciar backend em segundo plano
echo "🚀 Iniciando backend na porta 59835..."
npm run dev &
BACKEND_PID=$!

# Voltar para raiz
cd ..

# Configurar frontend
echo "🔧 Configurando frontend..."
cd frontend

# Instalar dependências se necessário
if [ ! -d "build" ]; then
    flutter pub get
fi

# Iniciar frontend web
echo "🌐 Iniciando frontend web na porta 8080..."
flutter run -d web-server --web-port=8080 --web-hostname=0.0.0.0 &
FRONTEND_PID=$!

# Voltar para raiz
cd ..

echo ""
echo "🎉 Sistema iniciado com sucesso!"
echo ""
echo "📱 Frontend: https://$CODESPACE_NAME-8080.app.github.dev"
echo "🔌 Backend: https://$CODESPACE_NAME-59835.app.github.dev"
echo ""
echo "👤 Usuário de teste:"
echo "   Email: admin@pcm.com.br"
echo "   Senha: admin123"
echo ""
echo "Pressione Ctrl+C para parar todos os serviços"

# Aguardar processos
wait $BACKEND_PID $FRONTEND_PID