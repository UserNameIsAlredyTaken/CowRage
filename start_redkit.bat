@echo off
rem REDkit crashes on start when it loads its own script cache. This removes the cache and starts REDkit.
rem Only copies are removed, the scripts themselves are in cowrage\workspace\scripts.

tasklist /fi "imagename eq editor.exe" | "%SystemRoot%\System32\find.exe" /i "editor.exe" >nul
if not errorlevel 1 (
	echo REDkit is already running. Close it first.
	pause
	exit /b 1
)

if exist "%~dp0cowrage\cache\scripts\" rmdir /s /q "%~dp0cowrage\cache\scripts"
if exist "%~dp0cowrage\cache\scripts\" (
	echo Could not remove cowrage\cache\scripts
	pause
	exit /b 1
)

start "" "steam://rungameid/2684660"
