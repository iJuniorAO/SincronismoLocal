@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion

:: ==========================================
:: CONFIGURAÇÕES
:: ==========================================
set "ORIGEM=D:"
set "DESTINO=C:\Users\Ismael\OneDrive - Mumix\BaseDados\RP"
set "DESTINO2=C:\Users\Ismael\Mumix\Logística - General\dados"
set "ARQUIVO=produtos_rp.txt"

:: Intervalo de verificação em segundos
set "INTERVALO=120"
:: ==========================================

if not exist "%ORIGEM%\%ARQUIVO%" (
    echo [%date% %time:~0,8%] [AVISO] Aguardando o arquivo %ARQUIVO% aparecer em %ORIGEM%\...
)

if not exist "%DESTINO%\" (
	echo [%date% %time:~0,8%] [ERRO] A pasta de destino 1 nao foi encontrada:
	echo "%DESTINO%"
	echo.
	pause
	exit /b 1
	
)
if not "%DESTINO2%"=="" (
	if not exist "%DESTINO2%\" (
		echo [%date% %time:~0,8%] [ERRO] A pasta de destino 2 nao foi encontrada:
		echo "%DESTINO2%"
		echo.
		pause
		exit /b 1
	)
)

echo Iniciando o monitoramento do servidor...
echo.
echo Iniciando monitoramento em: %ORIGEM%\
echo Destino configurado: %DESTINO%
if not "%DESTINO2%"=="" echo Destino2 configurado: %DESTINO2%

:LOOP
:: Verifica e copia para o DESTINO 1 (sem barra invertida antes das aspas)
robocopy "%ORIGEM%" "%DESTINO%" "%ARQUIVO%" /XO /R:2 /W:1 > "%temp%\robo1.log"
set "STATUS1=%errorlevel%"

if !STATUS1! GEQ 8 (
    echo [%date% %time:~0,8%] [ERRO] Falha ao copiar para Drive 1 ^(Codigo !STATUS1!^):
    type "%temp%\robo1.log" | findstr /i "ERRO ERROR"
) else if !STATUS1! EQU 1 (
    echo [%date% %time:~0,8%] [Atualizado] Drive 1: %ARQUIVO%
)

:: Verifica e copia para o DESTINO 2
if not "%DESTINO2%"=="" (
    robocopy "%ORIGEM%" "%DESTINO2%" "%ARQUIVO%" /XO /R:2 /W:1 > "%temp%\robo2.log"
    set "STATUS2=%errorlevel%"

    if !STATUS2! GEQ 8 (
        echo [%date% %time:~0,8%] [ERRO] Falha ao copiar para Drive 2 ^(Codigo !STATUS2!^):
        type "%temp%\robo2.log" | findstr /i "ERRO ERROR"
    ) else if !STATUS2! EQU 1 (
        echo [%date% %time:~0,8%] [Atualizado] Drive 2: %ARQUIVO%
    )
)

timeout /t %INTERVALO% /nobreak >nul
goto LOOP