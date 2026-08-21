@echo off
setlocal
set "FLUTTER=C:\Users\Asus\flutter\bin\flutter.bat"
set "DART=C:\Users\Asus\flutter\bin\dart.bat"
cd /d D:\mca\project\Clarion
echo === flutter test ===
call "%FLUTTER%" test
echo FLUTTER_TEST_EXIT=%ERRORLEVEL%
echo === dart analyze lib test ===
call "%DART%" analyze lib test
echo DART_ANALYZE_EXIT=%ERRORLEVEL%
echo === flutter analyze lib test ===
call "%FLUTTER%" analyze lib test
echo FLUTTER_ANALYZE_EXIT=%ERRORLEVEL%
exit /b 0
