@echo off
setlocal EnableExtensions DisableDelayedExpansion
if "%~2"=="" goto usage
if not "%~3"=="" if /i not "%~3"=="--pack" goto usage
if not "%~4"=="" goto usage
if not exist "%~f1" goto usage
if exist "%~f2" goto usage
set "PET_OUTPUT=%~f2"
set "PET_INPUT=%~f1"
set "fx=%SystemRoot%\Microsoft.NET\Framework64\v4.0.30319"
if not exist "%fx%\csc.exe" set "fx=%SystemRoot%\Microsoft.NET\Framework\v4.0.30319"
if not exist "%fx%\csc.exe" (
    echo Requires .NET Framework 4.8 with csc.exe.
    exit /b 1
)
set "refs=/reference:PresentationCore.dll,PresentationFramework.dll,WindowsBase.dll,System.Xaml.dll,System.Drawing.dll,System.Windows.Forms.dll"
mkdir "%PET_OUTPUT%" || exit /b 1
pushd "%~dp0..\assets\windows" || exit /b 1
set "PET_CHECK=%TEMP%\PawPair-%RANDOM%-%RANDOM%-check.dll"
if exist "%PET_CHECK%" goto failure
"%fx%\csc.exe" /nologo /codepage:65001 /target:library /lib:"%fx%\WPF" %refs% /out:"%PET_CHECK%" *.cs
if errorlevel 1 goto failure
powershell.exe -NoProfile -NonInteractive -Command "$ErrorActionPreference='Stop'; [void][Reflection.Assembly]::LoadFrom($env:PET_CHECK); [Sheet]::Inspect($env:PET_INPUT,$env:PET_OUTPUT)"
if errorlevel 1 goto checkfailed
del "%PET_CHECK%"
if /i not "%~3"=="--pack" goto done
copy /b "%PET_INPUT%" "%PET_OUTPUT%\Pet.png" >nul || goto failure
set "src=%CD%"
pushd "%PET_OUTPUT%" || goto failure
"%fx%\csc.exe" /nologo /codepage:65001 /target:winexe /platform:anycpu /optimize+ /lib:"%fx%\WPF" %refs% /resource:Pet.png,Pet /out:MyPet.exe "%src%\*.cs"
set "status=%errorlevel%"
del "Pet.png"
popd
if not "%status%"=="0" goto failure
:done
popd
echo Output "%PET_OUTPUT%"
exit /b 0
:checkfailed
del "%PET_CHECK%"
:failure
popd
exit /b 1
:usage
echo Usage: windows.cmd "path to image" "new output directory" [--pack]
exit /b 2
