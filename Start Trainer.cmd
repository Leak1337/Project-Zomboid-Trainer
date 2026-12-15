@echo off
setlocal
set "game=%~dp0"
if not exist "%game%ProjectZomboid64.exe" (
    echo Place Start Trainer.cmd beside ProjectZomboid64.exe and run it again.
    pause
    exit /b 1
)
pushd "%game%" || exit /b 1
start "" "%game%ProjectZomboid64.exe" -debug
popd
