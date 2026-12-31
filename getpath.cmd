@echo off
setlocal

rem Flags may appear anywhere before --; every argument after -- is the path.
rem / forms are cmd-style aliases; flag names are case-insensitive like ps1.
set "copy=yes"
set "endopts="
set "path="
set "npaths=0"
:parse_args
if "%~1"=="" goto args_done
set "a=%~1"
if defined endopts goto positional
if /i "%a%"=="--" (set "endopts=1" & shift & goto parse_args)
if /i "%a%"=="-h" goto usage_out
if /i "%a%"=="--help" goto usage_out
if /i "%a%"=="/?" goto usage_out
if /i "%a%"=="/h" goto usage_out
if /i "%a%"=="/help" goto usage_out
if /i "%a%"=="-n" (set "copy=no" & shift & goto parse_args)
if /i "%a%"=="--no-copy" (set "copy=no" & shift & goto parse_args)
if /i "%a%"=="/n" (set "copy=no" & shift & goto parse_args)
if /i "%a%"=="/no-copy" (set "copy=no" & shift & goto parse_args)
:positional
set /a npaths+=1
if "%path%"=="" set "path=%a%"
shift
goto parse_args
:args_done
if not %npaths%==1 goto usage_err
if "%path%"=="" goto usage_err
set "target=%path%"

rem * and ? are illegal in Windows names but if exist treats them as wildcards.
set "i=0"
:scan_wild
call set "wc=%%target:~%i%,1%%"
if not defined wc goto wild_ok
if "%wc%"=="*" goto not_found
if "%wc%"=="?" goto not_found
set /a i+=1
goto scan_wild
:wild_ok
if not exist "%target%" goto not_found

rem Build an absolute path without ~ modifiers: they corrupt names containing %.
set "t=%target%"
set "t=%t:/=\%"
if not "%t:~1,2%"==":\" if not "%t:~0,2%"=="\\" (
    if "%t:~0,1%"=="\" (
        if "%CD:~0,2%"=="\\" (set "t=%CD%\%t:~1%") else (set "t=%CD:~0,2%%t%")
    ) else (
        if "%CD:~-1%"=="\" (set "t=%CD%%t%") else (set "t=%CD%\%t%")
    )
)

rem Remove trailing backslashes, keeping drive roots such as C:\.
:strip_bs
if "%t:~-1%"=="\" if not "%t:~-2%"==":\" (
    set "t=%t:~0,-1%"
    goto strip_bs
)

rem A directory resolves through pushd; %CD% keeps the logical path.
pushd "%t%" 2>nul
if errorlevel 1 goto is_file
set "resolved=%CD%"
popd
goto have_path

:is_file
rem Split at the last backslash: for /f keeps the first token and the rest.
set "rest=%t%"
set "diracc="
if "%t:~0,2%"=="\\" (
    set "rest=%t:~2%"
    set "diracc=\\"
)
:tokloop
for /f "tokens=1,* delims=\" %%A in ("%rest%") do (set "segA=%%A" & set "segB=%%B")
if "%segB%"=="" goto tok_done
set "diracc=%diracc%%segA%\"
set "rest=%segB%"
goto tokloop
:tok_done
set "name=%segA%"
set "dir=%diracc%"
pushd "%dir%" 2>nul
if errorlevel 1 goto not_found
if "%CD:~-1%"=="\" (set "resolved=%CD%%name%") else (set "resolved=%CD%\%name%")
popd

:have_path
rem set /p prints without a newline; echo. adds the final CRLF.
<nul set /p "GP_OUT=%resolved%"&echo.
if not "%copy%"=="yes" exit /b 0

rem clip.exe needs UTF-16LE on stdin. cmd /u emits Unicode for internal
rem commands, and !GP_PATH! expands after parsing so & % ! stay literal.
set "GP_PATH=%resolved%"
where clip >nul 2>nul
if errorlevel 1 goto no_clip
cmd /u /v:on /c "<nul set /p X=!GP_PATH!"|clip
if errorlevel 1 goto no_clip
exit /b 0

:no_clip
echo getpath: clipboard unavailable; use --no-copy to print only.>&2
exit /b 0

:not_found
echo getpath: path not found: %target%>&2
exit /b 1

:usage_err
call :usage 1>&2
exit /b 2

:usage_out
call :usage
exit /b 0

:usage
echo Usage: getpath [-n^|--no-copy^|/n^|/no-copy] [--] ^<path^>
echo Print the absolute path of an existing file or directory.
echo   -n, --no-copy, /n, /no-copy  Do not copy the path to the clipboard.
echo   -h, --help, /?, /h, /help    Show this help.
exit /b 0
