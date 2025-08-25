@echo off
echo ========================================
echo Port Checker - IIS Deployment Script
echo ========================================
echo.

REM Check if running as administrator
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo ERROR: This script must be run as Administrator
    echo Please right-click and "Run as Administrator"
    pause
    exit /b 1
)

echo Checking Python installation...
python --version >nul 2>&1
if %errorLevel% neq 0 (
    echo ERROR: Python is not installed or not in PATH
    echo Please install Python 3.7+ and add it to PATH
    pause
    exit /b 1
)

echo Installing wfastcgi...
pip install wfastcgi

echo Enabling wfastcgi...
wfastcgi-enable

echo.
echo ========================================
echo Deployment Steps Completed
echo ========================================
echo.
echo Next steps:
echo 1. Copy all application files to your IIS website directory
echo 2. Update web.config with correct paths:
echo    - PYTHONPATH: Your application folder path
echo    - scriptProcessor: Your Python installation path
echo 3. Create IIS website/application pointing to your folder
echo 4. Set Application Pool to "No Managed Code"
echo 5. Ensure IIS_IUSRS has proper permissions
echo.
echo See README.md for detailed configuration instructions
echo.
pause
