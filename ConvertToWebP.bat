@echo off
setlocal enabledelayedexpansion
title Image to WebP Converter
color 0A

:: ============================================================
::  ConvertToWebP.bat
::  Converts all JPG/PNG images in a folder to WebP format
::  Quality: 80%% (medium - good balance of quality and size)
::  Output:  Saved to a "webp_output" subfolder
:: ============================================================

:: Check if cwebp is available
where cwebp >nul 2>&1
if %errorlevel% neq 0 (
    echo.
    echo  ERROR: cwebp.exe not found!
    echo.
    echo  To fix this, download Google's WebP tools:
    echo    https://developers.google.com/speed/webp/download
    echo.
    echo  Then either:
    echo    1. Place cwebp.exe in the same folder as this script, OR
    echo    2. Add the libwebp "bin" folder to your system PATH
    echo.
    pause
    exit /b 1
)

:: Ask user for the input folder
echo.
echo  ========================================
echo    Image to WebP Converter
echo  ========================================
echo.
set "INPUT_FOLDER="
set /p "INPUT_FOLDER=  Enter the folder path containing images (or press Enter for current folder): "

:: Default to current directory if nothing entered
if "%INPUT_FOLDER%"=="" set "INPUT_FOLDER=%~dp0"

:: Remove trailing backslash if present, then re-add for consistency
if "%INPUT_FOLDER:~-1%"=="\" set "INPUT_FOLDER=%INPUT_FOLDER:~0,-1%"

:: Remove surrounding quotes if present
set "INPUT_FOLDER=%INPUT_FOLDER:"=%"

:: Check if folder exists
if not exist "%INPUT_FOLDER%\" (
    echo.
    echo  ERROR: Folder not found: %INPUT_FOLDER%
    echo.
    pause
    exit /b 1
)

:: Create output folder
set "OUTPUT_FOLDER=%INPUT_FOLDER%\webp_output"
if not exist "%OUTPUT_FOLDER%" mkdir "%OUTPUT_FOLDER%"

:: Set quality
set QUALITY=80

:: Count files first
set /a TOTAL=0
for %%f in ("%INPUT_FOLDER%\*.jpg" "%INPUT_FOLDER%\*.jpeg" "%INPUT_FOLDER%\*.png") do (
    set /a TOTAL+=1
)

if %TOTAL%==0 (
    echo.
    echo  No JPG or PNG files found in: %INPUT_FOLDER%
    echo.
    pause
    exit /b 0
)

echo.
echo  Found %TOTAL% image(s) to convert.
echo  Quality: %QUALITY%%%%
echo  Output:  %OUTPUT_FOLDER%
echo.
echo  Converting...
echo.

:: Convert each file
set /a COUNT=0
set /a SUCCESS=0
set /a FAILED=0

for %%f in ("%INPUT_FOLDER%\*.jpg" "%INPUT_FOLDER%\*.jpeg" "%INPUT_FOLDER%\*.png") do (
    set /a COUNT+=1
    set "FILENAME=%%~nf"

    echo  [!COUNT!/%TOTAL%] Converting: %%~nxf

    cwebp -q %QUALITY% "%%f" -o "%OUTPUT_FOLDER%\!FILENAME!.webp" >nul 2>&1

    if !errorlevel! equ 0 (
        set /a SUCCESS+=1

        :: Show file size comparison
        set "ORIG_SIZE=%%~zf"
        for %%s in ("%OUTPUT_FOLDER%\!FILENAME!.webp") do set "NEW_SIZE=%%~zs"

        :: Calculate sizes in KB
        set /a ORIG_KB=!ORIG_SIZE! / 1024
        set /a NEW_KB=!NEW_SIZE! / 1024

        echo           Done: !ORIG_KB! KB -^> !NEW_KB! KB
    ) else (
        set /a FAILED+=1
        echo           FAILED to convert %%~nxf
    )
)

:: Summary
echo.
echo  ========================================
echo    Conversion Complete!
echo  ========================================
echo.
echo  Total files:   %TOTAL%
echo  Successful:    %SUCCESS%
if %FAILED% gtr 0 echo  Failed:        %FAILED%
echo.
echo  Output folder: %OUTPUT_FOLDER%
echo.

:: Open output folder
set "OPEN_FOLDER="
set /p "OPEN_FOLDER=  Open output folder? (Y/N): "
if /i "%OPEN_FOLDER%"=="Y" explorer "%OUTPUT_FOLDER%"

echo.
pause
