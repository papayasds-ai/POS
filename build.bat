@echo off
REM ============================================================================
REM Restaurant POS & KDS - Build Script
REM Builds Windows EXE and Android APK from a single Flutter codebase
REM ============================================================================

setlocal enabledelayedexpansion

echo.
echo ============================================================================
echo  Restaurant POS & KDS - Cross-Platform Build Script
echo ============================================================================
echo.

REM Check if Flutter is installed
flutter --version >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Flutter is not installed or not in PATH
    echo.
    echo Please install Flutter from https://flutter.dev/docs/get-started/install
    echo Then add it to your system PATH and restart this script.
    echo.
    pause
    exit /b 1
)

echo [OK] Flutter found
flutter --version | findstr /R /C:"^Flutter"

REM Get project directory
set PROJECT_DIR=%~dp0
cd /d "%PROJECT_DIR%"

echo.
echo [INFO] Project directory: %PROJECT_DIR%

REM Clean previous builds
echo.
echo [STEP 1/6] Cleaning previous builds...
flutter clean >nul 2>&1
if exist build rd /s /q build 2>nul
if exist *.exe del *.exe 2>nul
echo [OK] Clean complete

REM Get dependencies
echo.
echo [STEP 2/6] Getting dependencies...
flutter pub get
if errorlevel 1 (
    echo [ERROR] Failed to get dependencies
    pause
    exit /b 1
)
echo [OK] Dependencies resolved

REM Generate code (Drift database, etc.)
echo.
echo [STEP 3/6] Generating code...
dart run build_runner build --delete-conflicting-outputs
if errorlevel 1 (
    echo [WARNING] Code generation had issues (continuing anyway)
)
echo [OK] Code generation complete

REM Build for Windows
echo.
echo [STEP 4/6] Building Windows executable...
flutter build windows --release
if errorlevel 1 (
    echo [ERROR] Windows build failed
    pause
    exit /b 1
)
echo [OK] Windows build complete

REM Copy Windows executable to output folder
echo.
echo [STEP 5/6] Preparing Windows output...
set WIN_OUTPUT=%PROJECT_DIR%/build_output/windows
if not exist "%WIN_OUTPUT%" mkdir "%WIN_OUTPUT%"
xcopy /E /I /Y "build\windows\x64\runner\Release\*" "%WIN_OUTPUT%\" >nul
echo [OK] Windows executable copied to: %WIN_OUTPUT%

REM Build for Android
echo.
echo [STEP 6/6] Building Android APK...
flutter build apk --release --split-per-abi
if errorlevel 1 (
    echo [ERROR] Android build failed
    pause
    exit /b 1
)
echo [OK] Android build complete

REM Copy Android APKs to output folder
echo.
echo [INFO] Preparing Android output...
set ANDROID_OUTPUT=%PROJECT_DIR%/build_output/android
if not exist "%ANDROID_OUTPUT%" mkdir "%ANDROID_OUTPUT%"
copy /Y "build\app\outputs\flutter-apk\*.apk" "%ANDROID_OUTPUT%\" >nul
echo [OK] Android APKs copied to: %ANDROID_OUTPUT%

REM Summary
echo.
echo ============================================================================
echo  BUILD COMPLETE!
echo ============================================================================
echo.
echo Windows Executable:
echo   %WIN_OUTPUT%\restaurant_pos_kds.exe
echo.
echo Android APKs (split by architecture):
for %%f in ("%ANDROID_OUTPUT%\*.apk") do (
    echo   %%~nxf
)
echo.
echo ============================================================================
echo  DEPLOYMENT NOTES:
echo ============================================================================
echo.
echo WINDOWS (POS Terminals / Desktop):
echo   1. Copy the entire '%WIN_OUTPUT%' folder to target machine
echo   2. Run 'restaurant_pos_kds.exe' - no installation required
echo   3. Requires Windows 10/11 (x64)
echo.
echo ANDROID (Tablets / Phones / POS Devices):
echo   1. Install the appropriate APK for device architecture:
echo      - arm64-v8a: Modern 64-bit devices (most common)
echo      - armeabi-v7a: Older 32-bit devices
echo      - x86_64: Android emulators / Intel devices
echo   2. Enable 'Install from unknown sources' in Android settings
echo   3. Minimum Android 5.0 (API 21)
echo.
echo NETWORK SYNC:
echo   - Ensure all devices are on the same local network
echo   - Configure printer IP in Admin Settings > Printer
echo   - KDS screens auto-discover orders via local database sync
echo.
echo ============================================================================

REM Create a simple launcher script for Windows
echo @echo off > "%WIN_OUTPUT%\launch_pos.bat"
echo start "" "restaurant_pos_kds.exe" >> "%WIN_OUTPUT%\launch_pos.bat"
echo @echo off > "%WIN_OUTPUT%\launch_kds.bat"
echo start "" "restaurant_pos_kds.exe" --kds >> "%WIN_OUTPUT%\launch_kds.bat"

echo [INFO] Launcher scripts created for Windows (launch_pos.bat, launch_kds.bat)
echo.

pause