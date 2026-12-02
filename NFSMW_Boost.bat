@echo off
setlocal enabledelayedexpansion
title NFS Most Wanted - Gaming Launcher & INI Generator

set "GAME_EXE=speed.exe"
set "INI_DIR=%~dp0scripts"
set "INI_FILE=%INI_DIR%\NFSMW_FrameLimiter.ini"

if not exist "%~dp0%GAME_EXE%" (
    echo [ERROR] %GAME_EXE% tidak ditemukan di folder ini:
    echo %~dp0
    pause
    exit /b 1
)

:: Buat folder scripts dan file .ini template jika belum ada
if not exist "%INI_DIR%" mkdir "%INI_DIR%"
if not exist "%INI_FILE%" (
    (
        echo [FrameLimiter]
        echo ; Ganti Enabled=1 dan TargetFPS=60 jika plugin .asi limiter Anda mendukung file ini
        echo Enabled=0
        echo TargetFPS=60
        echo VSync=1
        echo.
        echo [Process]
        echo Priority=High
    ) > "%INI_FILE%"
    echo [OK] File konfigurasi dibuat: "%INI_FILE%"
)

:: Simpan power plan aktif saat ini
for /f "tokens=4" %%G in ('powercfg /getactivescheme') do set "OLD_PLAN=%%G"

:: Aktifkan High Performance (8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c) jika tersedia
powercfg /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c >nul 2>&1
if %errorlevel% equ 0 (
    echo [OK] Power Plan diubah ke High Performance.
) else (
    echo [INFO] High Performance plan tidak tersedia, memakai plan aktif.
)

:: Jalankan speed.exe dengan prioritas High dan tunggu sampai selesai
echo [INFO] Menjalankan %GAME_EXE%...
start "NFSMW" /high /wait "%~dp0%GAME_EXE%"

:: Kembalikan power plan semula setelah game tertutup
if defined OLD_PLAN (
    powercfg /setactive %OLD_PLAN% >nul 2>&1
    echo [OK] Power Plan dikembalikan ke semula.
)

echo [SELESAI] Sesi game berakhir.
timeout /t 2 >nul
endlocal