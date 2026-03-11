@echo off
setlocal enabledelayedexpansion

:: 1. 필수 폴더 점검 및 생성
if not exist "cu_f" mkdir "cu_f"
if not exist "exe_f" mkdir "exe_f"
if not exist "header" mkdir "header"

:: 2. VS 컴파일러 환경 로드 
where cl.exe >nul 2>nul
if %errorlevel% neq 0 (
    if exist "C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars64.bat" (
        call "C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars64.bat" >nul
        echo [ALFRED] Visual Studio Environment Initialized.
    )
)

:: 3. 명령 처리부
set "CMD=%~1"
if /I "%CMD%"=="e" goto :cmd_np
if /I "%CMD%"=="r" goto :cmd_nb

echo Usage: nv e [filename] (Edit) / nv r [filename] (Run)
goto :eof [cite: 13]

:cmd_np
set "FNAME=%~2"
if "%FNAME%"=="" echo [ERROR] Filename required. & goto :eof
set "TARGET=cu_f\%FNAME%"
if not "%~x2"==".cu" set "TARGET=%TARGET%.cu"

if not exist "%TARGET%" (
    powershell -NoProfile -Command "$enc = New-Object System.Text.UTF8Encoding $true; [System.IO.File]::WriteAllText('%TARGET%', '', $enc)"
    echo [NEW] Created source in cu_f: %FNAME%.cu
)
start notepad "%TARGET%"
goto :eof

:cmd_nb
set "FNAME=%~2"
if "%FNAME%"=="" echo [ERROR] Filename required. & goto :eof 
echo [ALFRED] Compiling with graphics support: cu_f\%FNAME%.cu ...

:: -lglut64 링크 추가 및 경고 억제 옵션 추가 
nvcc -I"./header/common" -L"./header/lib" -lglew32 -lglut64 -lopengl32 -lglu32 "cu_f\%FNAME%.cu" -o "exe_f\%FNAME%.exe" -Xcompiler "/wd4819" --diag-suppress 2464

if %errorlevel% equ 0 (
    echo [SUCCESS] Build Complete. Executing exe_f\%FNAME%.exe...
    echo -------------------------------------------------------
    "exe_f\%FNAME%.exe"
    echo.
    echo -------------------------------------------------------
) else (
    echo [ERROR] Compilation failed. Please check the code or header path.
)
goto :eof