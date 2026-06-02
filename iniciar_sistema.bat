@echo off
chcp 65001 >nul
title Sistema Almoxarifado PCM - Iniciando...

echo ============================================
echo   Sistema Almoxarifado PCM
echo   Iniciando Backend e Frontend...
echo ============================================
echo.

:: Verificar se PostgreSQL está rodando
echo [1/4] Verificando PostgreSQL...
sc query postgresql-x64-18 | findstr "RUNNING" >nul
if errorlevel 1 (
    echo ERRO: PostgreSQL não está rodando!
    echo Inicie o serviço PostgreSQL primeiro.
    pause
    exit /b 1
)
echo PostgreSQL: OK

:: Iniciar Backend
echo.
echo [2/4] Iniciando Backend (AdonisJS)...
start "Backend - AdonisJS" cmd /k "cd /d "%~dp0backend" && npm run dev"

:: Aguardar backend iniciar
echo Aguardando backend iniciar (15 segundos)...
timeout /t 15 /nobreak >nul

:: Verificar se backend está rodando
echo [3/4] Verificando backend...
curl -s http://localhost:3334/health >nul 2>&1
if errorlevel 1 (
    echo AVISO: Backend pode não estar respondendo ainda. Continuando...
) else (
    echo Backend: OK
)

:: Iniciar Frontend Flutter
echo.
echo [4/4] Iniciando Frontend (Flutter Web)...
start "Frontend - Flutter" cmd /k "cd /d "%~dp0frontend" && flutter run -d chrome --web-port=3000"

echo.
echo ============================================
echo   Sistema iniciado!
echo   - Backend: http://localhost:3334
echo   - Frontend: http://localhost:3000
echo ============================================
echo.
echo Para parar, feche as janelas do terminal.
echo.
pause