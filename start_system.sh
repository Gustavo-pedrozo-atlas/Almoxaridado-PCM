#!/bin/bash

echo "================================================"
echo "  SISTEMA ALMOXARIFADO PCM - INICIANDO"
echo "================================================"
echo ""

# Verificar se Node.js está instalado
if ! command -v node &> /dev/null; then
    echo "ERRO: Node.js não está instalado!"
    echo "Instale Node.js de https://nodejs.org/"
    exit 1
fi

# Verificar se Dart/Flutter está instalado
if ! command -v dart &> /dev/null; then
    echo "ERRO: Dart/Flutter não está instalado!"
    echo "Instale Flutter de https://docs.flutter.dev/get-started/install"
    exit 1
fi

echo "[1/4] Verificando dependências... OK"
echo ""

# Iniciar backend AdonisJS
echo "[2/4] Iniciando backend AdonisJS na porta 3334..."
gnome-terminal --title="Backend - Almoxarifado PCM" -- bash -c "cd backend && npm run dev" &
BACKEND_PID=$!

# Aguardar backend iniciar
echo "[3/4] Aguardando backend iniciar (8 segundos)..."
sleep 8

# Verificar se backend está rodando
if ! netstat -tuln | grep -q ":3334"; then
    echo "ERRO: Backend não iniciou na porta 3334!"
    echo "Verifique se a porta está disponível."
    kill $BACKEND_PID 2>/dev/null
    exit 1
fi
echo "Backend AdonisJS iniciado com sucesso!"
echo ""

# Iniciar frontend
echo "[4/4] Iniciando frontend Flutter Web na porta 8081..."
gnome-terminal --title="Frontend - Almoxarifado PCM" -- bash -c "cd frontend && flutter run -d chrome --web-port=8081" &

echo ""
echo "================================================"
echo "  SISTEMA INICIADO COM SUCESSO!"
echo "================================================"
echo ""
echo "Backend:  http://localhost:3334"
echo "Frontend: http://localhost:8081"
echo ""
echo "Login padrão:"
echo "  Email: admin@pcm.com.br"
echo "  Senha: admin123"
echo ""
echo "Para encerrar, feche as janelas do terminal."
echo "================================================"

# Manter script rodando
wait
