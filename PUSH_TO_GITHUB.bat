@echo off
REM ============================================================================
REM Push Restaurant POS to GitHub - Run this ONCE to set up the repo
REM ============================================================================

echo.
echo ============================================================================
echo  Restaurant POS/KDS - GitHub Setup Script
echo ============================================================================
echo.
echo This script will initialize git, commit all files, and push to:
echo   https://github.com/papayasds-ai/POS
echo.
echo Prerequisites:
echo   - Git installed (https://git-scm.com/)
echo   - GitHub account with access to the repo
echo   - GitHub Personal Access Token (PAT) with 'repo' scope
echo.

REM Check if git is installed
git --version >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Git is not installed
    echo Please install from https://git-scm.com/download/win
    pause
    exit /b 1
)

echo [OK] Git found
git --version

echo.
echo Initializing repository...

REM Initialize git if not already
if not exist .git (
    git init
    echo [OK] Git initialized
) else (
    echo [OK] Git already initialized
)

REM Add remote if not exists
git remote get-url origin >nul 2>&1
if errorlevel 1 (
    git remote add origin https://github.com/papayasds-ai/POS.git
    echo [OK] Remote 'origin' added
) else (
    echo [OK] Remote 'origin' already exists
)

REM Configure user (needed for commits)
git config user.name "Your Name" 2>nul
git config user.email "your.email@example.com" 2>nul

echo.
echo Adding all files...
git add -A

echo.
echo Committing...
git commit -m "chore: initial commit - Restaurant POS & KDS with OTA updates"

echo.
echo Pushing to GitHub (main branch)...
echo.
echo You may be prompted for credentials.
echo Use your GitHub username and Personal Access Token (not password).
echo.
git push -u origin main

if errorlevel 1 (
    echo.
    echo [ERROR] Push failed. Common fixes:
    echo 1. Create a PAT at: https://github.com/settings/tokens
    echo 2. Use PAT as password (not your GitHub password)
    echo 3. Ensure PAT has 'repo' scope checked
    echo.
) else (
    echo.
    echo [SUCCESS] Code pushed to GitHub!
    echo.
    echo Next steps:
    echo 1. Go to: https://github.com/papayasds-ai/POS/actions
    echo 2. Watch the "Build & Release POS/KDS" workflow run
    echo 3. When it completes (green checkmark), go to Releases
    echo 4. Download the EXE/APKs or create a tag (v1.0.0) for a release
    echo.
)

pause