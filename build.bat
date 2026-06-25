@echo off
REM ============================================================
REM  build.bat  -  Assemble and Link DizzyWalk MASM Edition
REM  Auto-configured for this machine - Spring 2026
REM ============================================================
SETLOCAL

SET SRC=DizzyWalk.asm
SET OBJ=DizzyWalk.obj
SET EXE=DizzyWalk.exe

SET IRVINE_PATH=C:\Users\Dell\Downloads\Irvine\Irvine
SET ML_EXE=C:\Program Files\Microsoft Visual Studio\18\Community\VC\Tools\MSVC\14.44.35207\bin\Hostx64\x86\ml.exe
SET LINK_EXE=C:\Program Files\Microsoft Visual Studio\18\Community\VC\Tools\MSVC\14.44.35207\bin\Hostx64\x86\link.exe

echo.
echo [STEP 1] Assembling %SRC% ...
"%ML_EXE%" /c /coff /I"%IRVINE_PATH%" %SRC%
IF NOT EXIST %OBJ% ( echo. & echo ASSEMBLY FAILED. & pause & EXIT /B 1 )
echo [OK] %OBJ% created.

echo.
echo [STEP 2] Linking ...
"%LINK_EXE%" /subsystem:console /libpath:"%IRVINE_PATH%" /libpath:"C:\Program Files (x86)\Windows Kits\10\Lib\10.0.26100.0\um\x86" %OBJ% Irvine32.lib kernel32.lib user32.lib winmm.lib
IF NOT EXIST %EXE% ( echo. & echo LINK FAILED. & pause & EXIT /B 1 )
echo [OK] %EXE% created.

echo.
echo ============================================================
echo  BUILD SUCCEEDED - Launching DizzyWalk.exe
echo ============================================================
echo.
%EXE%
ENDLOCAL
