@echo off
title ECHO-ZERO Story Data Editor
cd /d "%~dp0"

echo =======================================================
echo     ECHO-ZERO // STORY DATA ^& FLOW EDITOR
echo =======================================================
echo.
echo Launching local server and opening editor in browser...
echo Target: story_data.gd
echo.
echo Press Ctrl+C in this window when you are done.
echo.

python editor_server.py
if %ERRORLEVEL% NEQ 0 (
    echo.
    echo Python was not found or encountered an error.
    echo Opening story_editor.html directly in your default browser...
    start "" "story_editor.html"
)
pause
