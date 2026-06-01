@echo off
echo ================================================
echo   SISTEMA ALMOXARIFADO PCM
echo ================================================
echo.

:: Verificar Node.js
where node >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo ERRO: Node.js nao instalado!
    pause
    exit /b 1
)

:: Verificar Flutter
where flutter >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo ERRO: Flutter nao instalado!
    pause
    exit /b 1
)

echo Iniciando backend...
start "Backend" cmd /k "cd backend && node server_express.js"

echo Aguardando backend iniciar...
timeout /t 5 /nobreak >nul

echo Iniciando frontend...
start "Frontend" cmd /k "cd frontend && flutter run -d chrome --web-port=8081"

echo.
echo ================================================
echo   SISTEMA INICIADO!
echo ================================================
echo.
echo Backend:  http://localhost:3333
echo Frontend: http://localhost:8081
echo.
echo Login: admin@pcm.com.br / admin123
echo.
echo Para fechar, feche as janelas do terminal.
echo ================================================
pause