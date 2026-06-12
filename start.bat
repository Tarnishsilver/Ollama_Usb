@echo off

set OLLAMA_MODELS=%~dp0Models

if "%1"=="" (
    set /p MODEL=Enter model name: 
) else (
    set MODEL=%1
)

start "" "%~dp0Ollama\ollama.exe" serve

timeout /t 3 >nul

"%~dp0Ollama\ollama.exe" run %MODEL%