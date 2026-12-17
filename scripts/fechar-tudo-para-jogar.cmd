@echo off
rem ============================================================
rem  Fecha programas que nao sao necessarios para jogar no VODKA,
rem  liberando VRAM, RAM e processador.
rem
rem  NAO fecha: vodka-launcher, vodka.exe, WebView2 (a tela do
rem  launcher usa), GameInput (controle), NVIDIA, Explorer, VS Code.
rem  Tudo volta ao normal quando voce abrir os programas de novo.
rem
rem  Mude para 1 abaixo o que tambem quiser fechar:
rem ============================================================
set FECHAR_LOGITECH=0
set FECHAR_DISCORD=0
set FECHAR_STEAM_EPIC=0
set FECHAR_SPOTIFY=0
rem ------------------------------------------------------------

title Fechar tudo para jogar
echo.
echo VRAM em uso ANTES:
nvidia-smi --query-gpu=memory.used --format=csv,noheader 2>nul
echo.

rem Navegador (o Edge reabre as abas depois)
call :fechar msedge.exe

rem Xbox Game Bar, widgets e sobreposicoes
call :fechar GameBar.exe
call :fechar GameBarFTServer.exe
call :fechar XboxGameBarWidgets.exe
call :fechar XboxPcAppFT.exe
call :fechar XboxPcApp.exe
call :fechar SpotifyXboxGamebarWebView.exe
call :fechar EdgeGameAssist.exe
call :fechar WidgetBoard.exe
call :fechar WidgetService.exe
call :fechar Widgets.exe
call :fechar MicrosoftStartFeedProvider.exe

rem Servicos do Windows de fundo que se reabrem sozinhos quando precisar
call :fechar CrossDeviceResume.exe
call :fechar PhoneExperienceHost.exe
call :fechar AppActions.exe
call :fechar SystemSettings.exe

rem Outros programas comuns que nao precisam ficar abertos
call :fechar OneDrive.exe
call :fechar ms-teams.exe
call :fechar Teams.exe
call :fechar LosslessScaling.exe

if "%FECHAR_LOGITECH%"=="1" (
  call :fechar lghub_system_tray.exe
  call :fechar lghub_agent.exe
  call :fechar lghub.exe
  call :fechar logioptionsplus_agent.exe
)
if "%FECHAR_DISCORD%"=="1" call :fechar Discord.exe
if "%FECHAR_STEAM_EPIC%"=="1" (
  call :fechar steam.exe
  call :fechar steamwebhelper.exe
  call :fechar EpicGamesLauncher.exe
  call :fechar EpicWebHelper.exe
)
if "%FECHAR_SPOTIFY%"=="1" call :fechar Spotify.exe

rem Espera a placa devolver a memoria antes de medir
timeout /t 3 /nobreak >nul
echo.
echo VRAM em uso DEPOIS:
nvidia-smi --query-gpu=memory.used --format=csv,noheader 2>nul
echo.
echo Pronto. Pode abrir o jogo pelo launcher.
echo.
pause
exit /b 0

:fechar
tasklist /fi "imagename eq %~1" 2>nul | find /i "%~1" >nul
if errorlevel 1 exit /b 0
taskkill /f /im "%~1" >nul 2>&1
if errorlevel 1 (echo   nao consegui fechar %~1) else (echo   fechado: %~1)
exit /b 0
