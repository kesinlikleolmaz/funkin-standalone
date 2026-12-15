@echo off
cd /d "%~dp0.."
haxelib install lime
haxelib install openfl
haxelib install flixel
haxelib run lime test windows
pause
