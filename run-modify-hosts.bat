@echo off
REM run-modify-hosts.bat
REM Ejecuta el PowerShell con privilegios para modificar hosts y renovar IP

set SCRIPT=%~dp0modify-hosts.ps1

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "Start-Process -FilePath 'powershell' -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File \"%SCRIPT%\"' -Verb RunAs"