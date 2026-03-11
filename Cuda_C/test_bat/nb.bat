@echo off
:: -------------------------------------------------------
:: Usage: build [filename]
:: Function: Auto-Detect VS Environment + Compile + Run
:: -------------------------------------------------------

:: 1. Check for filename input
if "%~1" == "" (
    echo [ALFRED] Please provide a filename to compile.
    echo Usage: nb filename
    goto :eof
)

set "TARGET=%~n1"

:: 2. Check for cl.exe (Is VS Environment loaded?)
where cl.exe >nul 2>nul
if %errorlevel% neq 0 (
    echo [ALFRED] 'cl.exe' not found in PATH.
    echo [ALFRED] Attempting to load Visual Studio 2022 Environment...

    :: Try Standard Path for VS 2022 Community
    if exist "C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars64.bat" (
        call "C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars64.bat" >nul
        echo [ALFRED] Environment Initialized successfully.
    ) else (
        echo [ERROR] Could not find 'vcvars64.bat'.
        echo [Check] Is Visual Studio installed in 'C:\Program Files\Microsoft Visual Studio\2022\Community'?
        goto :eof
    )
)

:: 3. Check if source file exists
if not exist "%TARGET%.cu" (
    echo [ALFRED] File '%TARGET%.cu' not found.
    goto :eof
)

echo.
echo [ALFRED] Compiling %TARGET%.cu... (Ignoring Warning C4819)

:: 4. Execute Compile
nvcc "%TARGET%.cu" -o "%TARGET%.exe" -Xcompiler "/wd4819"

:: 5. Check for errors
if %errorlevel% neq 0 (
    echo.
    echo [ALFRED] Compilation Failed!
    exit /b %errorlevel%
)

:: 6. Auto Run
echo [ALFRED] Build Successful. Executing %TARGET%.exe...
echo -------------------------------------------------------
"%TARGET%.exe"
echo.
echo -------------------------------------------------------
echo [ALFRED] Execution Finished.