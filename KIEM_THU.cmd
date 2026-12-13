@echo off
setlocal
cd /d "%~dp0" || exit /b 1

if not "%~2"=="" goto invalid
if "%~1"=="" goto all
if /I "%~1"=="all" goto all
if /I "%~1"=="mysql" goto mysql
if /I "%~1"=="web" goto web
if /I "%~1"=="help" goto help
if /I "%~1"=="/?" goto help
goto invalid

:all
rem Embedded H2 only, even if a legacy integration-test flag exists in the shell.
set "RUN_SQLSERVER_TESTS="
set "TIVAREK_MYSQL_TEST_URL="
call "%~dp0mvnw.cmd" -B -ntp -Dspring.profiles.active=test clean verify
exit /b %ERRORLEVEL%

:mysql
if not defined TIVAREK_MYSQL_TEST_USER goto setup_mysql
if not defined TIVAREK_MYSQL_TEST_PASSWORD goto setup_mysql
powershell.exe -NoLogo -NoProfile -Command "if ($env:TIVAREK_MYSQL_TEST_URL -cnotmatch '\Ajdbc:(mariadb|mysql)://(127[.]0[.]0[.]1|localhost)(:[0-9]+)?/[a-zA-Z0-9_]+_test\z') { exit 1 }"
if errorlevel 1 goto setup_mysql
set "RUN_SQLSERVER_TESTS="
call "%~dp0mvnw.cmd" -B -ntp "-Dtest=MySqlDialectTest,MySqlIntegrationTest" test
exit /b %ERRORLEVEL%

:web
rem Read-only HTTP checks against the local app, not a deployment.
powershell.exe -NoLogo -NoProfile -ExecutionPolicy RemoteSigned -File "%~dp0scripts\smoke-week18.ps1"
if errorlevel 1 exit /b 1
powershell.exe -NoLogo -NoProfile -ExecutionPolicy RemoteSigned -File "%~dp0scripts\test-week21-http.ps1"
exit /b %ERRORLEVEL%

:setup_mysql
echo [TIVAREK] Configure TIVAREK_MYSQL_TEST_URL, TIVAREK_MYSQL_TEST_USER, and TIVAREK_MYSQL_TEST_PASSWORD.
echo [TIVAREK] Only a dedicated local database ending in _test is accepted. See MYSQL_XAMPP.md.
exit /b 2

:help
echo Usage: KIEM_THU.cmd [all^|mysql^|web]
echo   all    Build and run JUnit/H2 ^(default^).
echo   mysql  Run MySQL/MariaDB integration tests on a dedicated local _test database.
echo   web    Read-only HTTP checks against http://127.0.0.1:8080.
exit /b 0

:invalid
echo [TIVAREK] Invalid arguments. Run KIEM_THU.cmd /? for help.
exit /b 2
