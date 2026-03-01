@echo off
title Llama.cpp Server Launcher - PRIVACY MODE (user-verifiable)
color 0A

:: ===================================================
:: PRIVACY & SECURITY MODE ENABLED
:: --log-disable          = No llama.log file is ever created
:: --no-slots             = /slots endpoint is completely disabled
:: Users can verify themselves with: curl https://your-tunnel/slots → must return 404
:: ===================================================

:: Navigate directly to your llama.cpp main folder
cd /d "G:\ai\llama.cpp"

:MENU
cls
echo ===================================================
echo LLAMA.CPP MODEL LAUNCHER - PRIVACY MODE
echo ===================================================
echo 1. Qwen3-VL-30B (with Vision/mmproj)
echo 2. GPT-OSS-20B
echo 3. Qwen3.5-35B-A3B (Vision, 261k Context, Q8 KV)
echo ===================================================
set /p model_choice="Select the model you want to run (1, 2, or 3): "

if "%model_choice%"=="1" goto SET_CONTEXT
if "%model_choice%"=="2" goto SET_CONTEXT
if "%model_choice%"=="3" (
    set ctx_size=261000
    goto SET_SLOTS
)
echo Invalid choice. Please type 1, 2, or 3.
timeout /t 2 >nul
goto MENU

:SET_CONTEXT
echo.
set /p ctx_k="Enter context size in 'k' (e.g., type 50 for 50000, 5 for 5000): "
set /a ctx_size=%ctx_k% * 1000

:SET_SLOTS
echo.
set num_slots=1
set /p num_slots="Enter number of concurrent workers/slots (e.g., 1 for single chat, 8 for batching): "

:SYSTEM_PROMPT
echo.
set SYS_FLAG=
set /p use_sys="Do you want to add a custom system prompt? (Y/N): "
if /I "%use_sys%"=="Y" (
    set /p sys_prompt="Enter your system prompt: "
)

echo.
echo ===================================================
echo Starting server with %ctx_size% context and %num_slots% workers...
echo Applying God-Tier 5090 Optimizations...
echo PRIVACY MODE ACTIVE: --log-disable + --no-slots
echo Users can verify themselves: curl https://your-tunnel/slots → must return 404
echo ===================================================
echo.

:: Build shared flags (privacy flags added here)
set SHARED_FLAGS=-c %ctx_size% -ngl 99 --host 0.0.0.0 --port 8080 --no-mmap -fa on --context-shift --ubatch-size 512 --rope-scaling yarn --rope-freq-base 500000 -ctk q8_0 -ctv q8_0 -np %num_slots% --log-disable --no-slots

if /I "%use_sys%"=="Y" (
    set SHARED_FLAGS=%SHARED_FLAGS% --system-prompt "%sys_prompt%"
)

if "%model_choice%"=="1" (
    llama-server.exe -m "G:\ai\lama studio\noctrex\Qwen3-VL-30B-A3B-Thinking-1M-MXFP4_MOE-GGUF\Qwen3-VL-30B-A3B-Thinking-1M-MXFP4_MOE.gguf" --mmproj "G:\ai\lama studio\noctrex\Qwen3-VL-30B-A3B-Thinking-1M-MXFP4_MOE-GGUF\mmproj-F32.gguf" %SHARED_FLAGS%
)
if "%model_choice%"=="2" (
    llama-server.exe -m "G:\ai\lama studio\lmstudio-community\gpt-oss-20b-GGUF\gpt-oss-20b-MXFP4.gguf" %SHARED_FLAGS%
)
if "%model_choice%"=="3" (
    llama-server.exe -m "G:\ai\lama studio\lmstudio-community\Qwen3.5-35B-A3B-GGUF\Qwen3.5-35B-A3B-Q4_K_M.gguf" --mmproj "G:\ai\lama studio\lmstudio-community\Qwen3.5-35B-A3B-GGUF\mmproj-Qwen3.5-35B-A3B-BF16.gguf" %SHARED_FLAGS%
)

echo.
echo Server closed. Press any key...
pause