@echo off
REM ============================================================================
REM Create a new release - Run this when you want to publish a new version
REM ============================================================================

echo.
echo ============================================================================
echo  Create New Release
echo ============================================================================
echo.

git tag >nul 2>&1
if errorlevel 1 (
    echo No existing tags found.
) else (
    echo Existing tags:
    git tag --sort=-v:refname | head -10
)

echo.
set /p VERSION="Enter version (e.g., v1.1.0): "
if "%VERSION%"=="" (
    echo No version entered. Exiting.
    pause
    exit /b 1
)

echo.
echo Creating tag %VERSION%...
git tag -a %VERSION% -m "Release %VERSION%"

echo.
echo Pushing tag to trigger build...
git push origin %VERSION%

if errorlevel 1 (
    echo.
    echo [ERROR] Push failed.
) else (
    echo.
    echo [SUCCESS] Tag %VERSION% pushed!
    echo.
    echo GitHub Actions will now:
    echo 1. Build Windows EXE + Android APKs
    echo 2. Create GitHub Release with downloadable assets
    echo 3. Update OTA manifest on 'ota-manifest' branch
    echo 4. Delete old releases (keep latest 5)
    echo.
    echo Watch progress at: https://github.com/papayasds-ai/POS/actions
)

pause