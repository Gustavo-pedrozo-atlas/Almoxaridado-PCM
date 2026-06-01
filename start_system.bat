@echo off
echo ================================================
echo   SISTEMA ALMOXARIFADO PCM - INICIANDO
echo ================================================
echo.

:: Verificar se Node.js está instalado
where node >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo ERRO: Node.js não está instalado!
    echo Instale Node.js de https://nodejs.org/
    pause
    exit /b 1
)

:: Verificar se Dart/Flutter está instalado
where dart >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo ERRO: Dart/Flutter não está instalado!
    echo Instale Flutter de https://docs.flutter.dev/get-started/install
    pause
    exit /b 1
)

echo [1/4] Verificando dependências... OK
echo.

:: Iniciar backend
echo [2/4] Iniciando backend na porta 3333...
start "Backend - Almoxarifado PCM" cmd /k "cd backend && node server_express.js"

:: Aguardar backend iniciar
echo [3/4] Aguardando backend iniciar (5 segundos)...
timeout /t 5 /nobreak >nul

:: Verificar se backend está rodando
netstat -ano | findstr :3333 >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo ERRO: Backend não iniciou na porta 3333!
    echo Verifique se a porta está disponível.
    pause
    exit /b 1
)
echo Backend iniciado com sucesso!
echo.

:: Iniciar frontend
echo [4/4] Iniciando frontend Flutter Web na porta 8080...
start "Frontend - Almoxarifado PCM" cmd /k "cd frontend && flutter run -d chrome --web-port=8080"

echo.
echo ================================================
echo   SISTEMA INICIADO COM SUCESSO!
echo ================================================
echo.
echo Backend:  http://localhost:3333
echo Frontend: http://localhost:8080
echo.
echo Login padrão:
echo   Email: admin@pcm.com.br
echo   Senha: admin123
echo.
echo Para encerrar, feche as janelas do terminal.
echo ================================================
pause