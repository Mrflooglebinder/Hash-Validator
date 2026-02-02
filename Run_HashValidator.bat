@echo off
:: ---------------------------------------------------------------------------
:: Script:      Run_HashValidator.bat
:: Description: Wrapper to launch HashValidator.ps1 with Bypass execution policy.
:: Author:      MrFlooglebinder
:: License:     MIT License
:: Source:      https://github.com/MrFlooglebinder/Hash-Validator
:: Copyright:   (c) 2026 MrFlooglebinder
:: ---------------------------------------------------------------------------

:: Pass all arguments (%*) to the PowerShell script and bypass execution policy
PowerShell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0HashValidator.ps1" %*

:: Pause only if the script ran successfully (prevents closing immediately on double-click)
if %errorlevel% equ 0 (
    echo.
    echo Execution Complete. Press any key to exit...
    pause >nul
)