@echo off
rem ==================================================================
rem  Compila o vodka.exe otimizado (PGO + Zen 3) a partir do codigo do
rem  VODKA 0.7.6 (commit 0f331e0) com o patch deste repositorio.
rem
rem  Uso:
rem    build-pgo.cmd gen   -> passo 1: exe instrumentado (jogue ~30 min
rem                           com ele; grava contadores a cada 60 s)
rem    build-pgo.cmd use   -> passo 2: exe final usando os contadores
rem    build-pgo.cmd plain -> sem PGO (x86-64-v3), mais rapido de compilar
rem
rem  Ajuste os caminhos abaixo para a sua maquina.
rem ==================================================================
set VCVARS=C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat
set SRC=C:\vodka-src
set PGO=C:\vodka-pgo
rem Rust 1.98.1 com o componente llvm-tools (rustup component add llvm-tools)

call "%VCVARS%" >nul || exit /b 1
cd /d "%SRC%" || exit /b 1

if /i "%1"=="gen" (
  rem O caminho dos contadores fica em apps\larp\src\main.rs (pgo_writer): ajuste-o tambem.
  set CARGO_TARGET_DIR=%SRC%\target-pgo
  set RUSTFLAGS=-C target-cpu=x86-64-v3 -Cprofile-generate=%PGO%\raw --cfg larp_pgo_gen --check-cfg=cfg(larp_pgo_gen)
  goto build
)
if /i "%1"=="use" (
  rem Junte os contadores antes:
  rem   llvm-profdata merge -o %PGO%\vodka.profdata %PGO%\raw\*.profraw
  set CARGO_TARGET_DIR=%SRC%\target
  set RUSTFLAGS=-C target-cpu=znver3 -Cprofile-use=%PGO%\vodka.profdata
  goto build
)
if /i "%1"=="plain" (
  set CARGO_TARGET_DIR=%SRC%\target
  set RUSTFLAGS=-C target-cpu=x86-64-v3
  goto build
)
echo Uso: build-pgo.cmd gen ^| use ^| plain
exit /b 1

:build
cargo build --release --locked -p larp
