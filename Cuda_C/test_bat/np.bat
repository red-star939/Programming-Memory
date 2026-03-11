@echo off
:: -------------------------------------------------------
:: Usage: np [filename] [option]
:: Auto-Detect logic:
::   .cu, .cpp, .h  -> UTF-8 with BOM (For MSVC Compiler)
::   Others (.txt)  -> UTF-8 No BOM   (Standard)
:: -------------------------------------------------------

if "%~1"=="" (
    echo [ALFRED] Please provide a filename.
    echo Usage: np filename.txt [u / 8 / b / a]
    goto :eof
)

set "FILENAME=%~1"
set "OPTION=%~2"
set "EXT=%~x1"

:: 파일이 이미 존재하면 바로 엽니다.
if exist "%FILENAME%" (
    echo [OPEN] Opening existing file: %FILENAME%
    start notepad "%FILENAME%"
    goto :eof
)

:: -------------------------------------------------------
:: 1. 사용자가 명시한 옵션이 있으면 최우선 처리
:: -------------------------------------------------------
if /I "%OPTION%"=="u" goto :make_unicode
if /I "%OPTION%"=="unicode" goto :make_unicode
if /I "%OPTION%"=="8" goto :make_utf8_nobom
if /I "%OPTION%"=="utf8" goto :make_utf8_nobom
if /I "%OPTION%"=="b" goto :make_utf8_bom
if /I "%OPTION%"=="bom" goto :make_utf8_bom
if /I "%OPTION%"=="a" goto :make_ansi
if /I "%OPTION%"=="ansi" goto :make_ansi

:: -------------------------------------------------------
:: 2. 옵션이 없을 때: 확장자에 따른 '지능형' 자동 선택
:: -------------------------------------------------------
:: 컴파일러(MSVC)가 예민한 파일들은 BOM을 넣어줍니다.
if /I "%EXT%"==".cu" goto :make_utf8_bom
if /I "%EXT%"==".c" goto :make_utf8_bom
if /I "%EXT%"==".cpp" goto :make_utf8_bom
if /I "%EXT%"==".h" goto :make_utf8_bom
if /I "%EXT%"==".hpp" goto :make_utf8_bom

:: 그 외(.txt, .md, .py 등)는 표준인 No BOM으로 갑니다.
goto :make_utf8_nobom

:: -------------------------------------------------------
:: 3. 파일 생성 루틴
:: -------------------------------------------------------

:make_utf8_bom
echo [NEW] Creating 'UTF-8 with BOM' file (Source Code Mode): %FILENAME%
powershell -NoProfile -Command "$enc = New-Object System.Text.UTF8Encoding $true; [System.IO.File]::WriteAllText('%FILENAME%', '', $enc)"
goto :open_editor

:make_utf8_nobom
echo [NEW] Creating 'UTF-8 No BOM' file (Standard Mode): %FILENAME%
powershell -NoProfile -Command "$enc = New-Object System.Text.UTF8Encoding $false; [System.IO.File]::WriteAllText('%FILENAME%', '', $enc)"
goto :open_editor

:make_unicode
echo [NEW] Creating 'Unicode (UTF-16 LE)' file: %FILENAME%
powershell -NoProfile -Command "$enc = [System.Text.Encoding]::Unicode; [System.IO.File]::WriteAllText('%FILENAME%', '', $enc)"
goto :open_editor

:make_ansi
echo [NEW] Creating 'ANSI' file: %FILENAME%
powershell -NoProfile -Command "$enc = [System.Text.Encoding]::Default; [System.IO.File]::WriteAllText('%FILENAME%', '', $enc)"
goto :open_editor

:open_editor
start notepad "%FILENAME%"