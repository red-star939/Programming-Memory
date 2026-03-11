@echo off
:: -------------------------------------------------------
:: [NV - Simple Switch v2.0]
:: Usage:
::   No args : Show Menu (np, nb, ls, exit)
::   With args: nv e [file] / nv r [file]
:: -------------------------------------------------------

:: 인자가 있으면 바로 명령 모드로 이동
if not "%~1"=="" goto :command_mode

:menu
cls
echo =================================================
echo  NV Selector               [Path: %CD%]
echo =================================================
echo.
echo   [1] np : Editor (Create / Edit)
echo   [2] nb : Builder (Compile / Run)
echo   [3] ls : List Files (Show Directory)
echo   [4] ex : Exit
echo.
echo =================================================
set /p "CHOICE=>> Select Option (1-4): "

if "%CHOICE%"=="1" goto :run_np
if "%CHOICE%"=="2" goto :run_nb
if "%CHOICE%"=="3" goto :run_ls
if "%CHOICE%"=="4" goto :eof
if /I "%CHOICE%"=="x" goto :eof
if /I "%CHOICE%"=="q" goto :eof
if /I "%CHOICE%"=="exit" goto :eof
goto :menu

:: -------------------------------------------------------
:: 1. np 실행 (Editor)
:: -------------------------------------------------------
:run_np
echo.
set "FNAME="
set "OPT="
set /p "FNAME=>> Filename to edit: "
if "%FNAME%"=="" goto :menu
set /p "OPT=>> [Option] Encoding (u/8/a) or Enter: "

call np.bat "%FNAME%" "%OPT%"
goto :eof

:: -------------------------------------------------------
:: 2. nb 실행 (Builder)
:: -------------------------------------------------------
:run_nb
echo.
set "TARGET="
set /p "TARGET=>> Target to build: "
if "%TARGET%"=="" goto :menu

call nb.bat "%TARGET%"
goto :eof

:: -------------------------------------------------------
:: 3. ls 실행 (List Files)
:: -------------------------------------------------------
:run_ls
echo.
echo [CUDA / C++ Source Files]
:: .cu, .cpp, .h, .bat 파일만 깔끔하게 먼저 보여줍니다.
dir /b *.cu *.cpp *.h *.bat 2>nul
echo.
echo ----------------------------------------
echo [All Files]
:: 전체 파일을 넓게(Wide) 보여줍니다.
dir /w
echo.
pause
goto :menu

:: -------------------------------------------------------
:: 명령 모드 (nv e file / nv r file)
:: -------------------------------------------------------
:command_mode
set "CMD=%~1"
set "ARG1=%~2"
set "ARG2=%~3"

if /I "%CMD%"=="e"    goto :cmd_np
if /I "%CMD%"=="np"   goto :cmd_np
if /I "%CMD%"=="edit" goto :cmd_np
if /I "%CMD%"=="r"    goto :cmd_nb
if /I "%CMD%"=="nb"   goto :cmd_nb
if /I "%CMD%"=="run"  goto :cmd_nb
if /I "%CMD%"=="l"    goto :run_ls
if /I "%CMD%"=="ls"   goto :run_ls
if /I "%CMD%"=="list" goto :run_ls

echo [NV] Unknown command.
goto :eof

:cmd_np
call np.bat "%ARG1%" "%ARG2%"
goto :eof

:cmd_nb
call nb.bat "%ARG1%"
goto :eof