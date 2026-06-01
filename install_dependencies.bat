@echo off
echo ================================================
echo   INSTALACAO DE DEPENDENCIAS - ALMOXARIFADO PCM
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

:: Verificar se npm está instalado
where npm >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo ERRO: npm não está instalado!
    pause
    exit /b 1
)

:: Verificar se Flutter está instalado
where flutter >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo ERRO: Flutter não está instalado!
    echo Instale Flutter de https://docs.flutter.dev/get-started/install
    pause
    exit /b 1
)

echo [1/3] Instalando dependências do backend...
cd backend
call npm install
if %ERRORLEVEL% NEQ 0 (
    echo ERRO: Falha na instalação das dependências do backend!
    pause
    exit /b 1
)
cd ..
echo Backend: OK
echo.

echo [2/3] Instalando dependências do frontend...
cd frontend
call flutter pub get
if %ERRORLEVEL% NEQ 0 (
    echo ERRO: Falha na instalação das dependências do frontend!
    pause
    exit /b 1
)
cd ..
echo Frontend: OK
echo.

echo [3/3] Verificando PostgreSQL...
netstat -ano | findstr :5432 >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo AVISO: PostgreSQL não está rodando na porta 5432!
    echo Certifique-se de que o PostgreSQL está instalado e em execução.
    echo Ou inicie o Docker com: docker-compose up -d postgres
) else (
    echo PostgreSQL: OK
)
echo.

echo ================================================
echo   INSTALACAO CONCLUIDA COM SUCESSO!
echo ================================================
echo.
echo Agora execute: start_system.bat
echo ================================================
pause