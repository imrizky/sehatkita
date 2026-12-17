@echo off
setlocal EnableExtensions

set "PROJECT=E:\Project\SehatKita\app"
if not defined FLUTTER_ROOT set "FLUTTER_ROOT=E:\Make a Game\flutter_windows_3.47.7-stable\flutter"
set "DART=%FLUTTER_ROOT%\bin\cache\dart-sdk\bin\dart.exe"
set "FLUTTER_SNAPSHOT=%FLUTTER_ROOT%\bin\cache\flutter_tools.snapshot"
set "ADB=%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe"
if not defined JAVA_HOME set "JAVA_HOME=C:\Program Files\Eclipse Adoptium\jdk-17.0.21.10002-hotspot"
set "ANDROID_HOME=%LOCALAPPDATA%\Android\Sdk"
set "ANDROID_SDK_ROOT=%ANDROID_HOME%"
set "ComSpec=%WINDIR%\SysWOW64\cmd.exe"
set "Path=%WINDIR%\SysWOW64;%JAVA_HOME%\bin;%ANDROID_HOME%\platform-tools;%Path%"

if not exist "%ADB%" (
  echo ADB tidak ditemukan: %ADB%
  exit /b 1
)
if not exist "%DART%" (
  echo Dart/Flutter tidak ditemukan: %DART%
  exit /b 1
)

echo === Perangkat Android via USB ===
"%ADB%" devices
set "DEVICE_ID="
for /f "skip=1 tokens=1,2" %%A in ('"%ADB%" devices') do if "%%B"=="device" if not defined DEVICE_ID set "DEVICE_ID=%%A"
if not defined DEVICE_ID (
  echo HP belum terdeteksi sebagai device. Aktifkan USB debugging, pilih Transfer File, lalu izinkan dialog debugging.
  exit /b 2
)

echo === Sambungkan backend Laragon melalui USB: HP 127.0.0.1:8000 ke laptop port 80 ===
"%ADB%" -s "%DEVICE_ID%" reverse tcp:8000 tcp:80
if errorlevel 1 exit /b 3

pushd "%PROJECT%" || exit /b 4
echo === Jalankan SehatKita di %DEVICE_ID% ===
"%DART%" "%FLUTTER_SNAPSHOT%" run -d "%DEVICE_ID%"
set "RESULT=%ERRORLEVEL%"
popd
exit /b %RESULT%
