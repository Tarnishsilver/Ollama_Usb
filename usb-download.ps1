# install-ollama-usb.ps1

$DriveRoot = Split-Path -Path $PSScriptRoot -Qualifier

$OllamaDir = Join-Path $DriveRoot "Ollama"
$ModelsDir = Join-Path $DriveRoot "Models"

Write-Host "Drive Root: $DriveRoot"
Write-Host "Ollama Dir: $OllamaDir"
Write-Host "Models Dir: $ModelsDir"

# Create Models folder
if (!(Test-Path $ModelsDir)) {
    New-Item -ItemType Directory -Path $ModelsDir | Out-Null
}

# Install Ollama to USB
$env:OLLAMA_INSTALL_DIR = $OllamaDir

Write-Host "Installing Ollama..."
irm https://ollama.com/install.ps1 | iex

# Set model location for this session
$env:OLLAMA_MODELS = $ModelsDir

# Start Ollama server
$OllamaExe = Join-Path $OllamaDir "ollama.exe"

if (!(Test-Path $OllamaExe)) {
    Write-Error "ollama.exe not found at $OllamaExe"
    exit 1
}

Write-Host "Starting Ollama server..."
Start-Process -FilePath $OllamaExe -ArgumentList "serve" -WindowStyle Hidden

Start-Sleep -Seconds 5

# Pull model
Write-Host "Downloading qwen2.5-coder:7b..."
& $OllamaExe pull qwen2.5-coder:7b

# Create start.bat
$StartBat = @'
@echo off

set OLLAMA_MODELS=%~dp0Models

if "%1"=="" (
    set MODEL=qwen2.5-coder:7b
) else (
    set MODEL=%1
)

start "" "%~dp0Ollama\ollama.exe" serve

timeout /t 3 >nul

"%~dp0Ollama\ollama.exe" run %MODEL%
'@

$StartBatPath = Join-Path $DriveRoot "start.bat"
Set-Content -Path $StartBatPath -Value $StartBat -Encoding ASCII

Write-Host ""
Write-Host "Done!"
Write-Host "Created: $StartBatPath"
Write-Host "Default model: qwen2.5-coder:7b"