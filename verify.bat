@echo off
setlocal enabledelayedexpansion

set IDENTITY=mechemjack@gmail.com
set NAMESPACE=file
set KEY_URL=https://raw.githubusercontent.com/JackMechem/public-keys/main/sign/yk-5c-nfc.pub

if "%~1"=="" (
    echo Usage: verify.bat ^<file^> [signature]
    exit /b 1
)

set FILE=%~1
if "%~2"=="" (
    set SIG=%~1.sig
) else (
    set SIG=%~2
)

if not exist "%FILE%" (
    echo Error: file not found: %FILE%
    exit /b 1
)

if not exist "%SIG%" (
    echo Error: signature not found: %SIG%
    exit /b 1
)

set TMPKEY=%TEMP%\yk-5c-nfc.pub
set ALLOWED=%TEMP%\allowed_signers_%RANDOM%

echo Fetching signing key...
curl -fsSL "%KEY_URL%" -o "%TMPKEY%"
if errorlevel 1 (
    echo Error: failed to fetch signing key
    exit /b 1
)

for /f "delims=" %%i in (%TMPKEY%) do echo %IDENTITY% %%i > "%ALLOWED%"

echo Verifying: %FILE%
echo Signature: %SIG%
echo.

ssh-keygen -Y verify -f "%ALLOWED%" -I "%IDENTITY%" -n "%NAMESPACE%" -s "%SIG%" < "%FILE%"
set RESULT=%ERRORLEVEL%

del "%TMPKEY%" 2>nul
del "%ALLOWED%" 2>nul

if %RESULT%==0 (
    echo.
    echo Verification PASSED
) else (
    echo.
    echo Verification FAILED
)

exit /b %RESULT%
