@echo off
setlocal

REM =================================================================
REM BAT-скрипт для создания Git-графа по точному текстовому описанию.
REM Версия 4.0 - На основе ручной спецификации пользователя.
REM =================================================================

REM Устанавливаем кодировку UTF-8 для корректного отображения текста
chcp 65001 >nul

echo [INFO] Полная очистка и подготовка репозитория...
if exist .git (
    rmdir /s /q .git
)
git init -b main >nul
git config user.name "user" >nul
git config user.email "user@example.com" >nul
echo [SUCCESS] Новый чистый репозиторий создан.
echo.

REM --- "В мейн (самой левой ветке) всего 7 кружочков (коммитов)" ---
REM Создадим первые два коммита, до точки первого ветвления.
echo [ETAP 1] Создание начальной истории в 'main'...
echo "c1" > file.txt && git add . && git commit -m "Initial commit" >nul
echo "c2" > file.txt && git add . && git commit -m "main: commit 2" >nul
echo [SUCCESS] Созданы первые 2 коммита в 'main'.
echo.

REM --- "На втором кружке от этой ветки идет еще одна ветка, там уже 4 коммита" ---
REM --- "от третьего кружка второй ветки идет еще одна ветка, где есть два коммита" ---
echo [ETAP 2] Создание боковой ветки и вложенной в нее ветки...
git checkout -b side_branch >nul 2>&1
echo "sb_c1" > side_file.txt && git add . && git commit -m "side_branch: commit 1" >nul
echo "sb_c2" > side_file.txt && git add . && git commit -m "side_branch: commit 2" >nul
echo "sb_c3" > side_file.txt && git add . && git commit -m "side_branch: commit 3" >nul

REM Создаем вложенную ветку от 3-го коммита боковой ветки
git checkout -b debug_branch >nul 2>&1
echo "db_c1" > debug_file.txt && git add . && git commit -m "debug_branch: commit 1" >nul
echo "db_c2" > debug_file.txt && git add . && git commit -m "debug_branch: commit 2" >nul

REM Возвращаемся в боковую ветку и делаем ее 4-й коммит
git checkout side_branch >nul 2>&1
echo "sb_c4" > side_file.txt && git add . && git commit -m "side_branch: commit 4" >nul
echo [SUCCESS] Создана 'side_branch' (4 коммита) и 'debug_branch' (2 коммита).
echo.

REM --- "На 5 кружке от ветки мейн также идет ветка" ---
echo [ETAP 3] Продолжение 'main' и создание второй боковой ветки...
git checkout main >nul 2>&1
echo "c3" > file.txt && git add . && git commit -m "main: commit 3" >nul
echo "c4" > file.txt && git add . && git commit -m "main: commit 4" >nul
echo "c5" > file.txt && git add . && git commit -m "main: commit 5" >nul

REM Создаем ветку от 5-го коммита
git checkout -b feature_branch >nul 2>&1
echo "fb_c1" > feature_file.txt && git add . && git commit -m "feature_branch: commit 1" >nul
echo [SUCCESS] Ветка 'main' доведена до 5 коммитов, создана 'feature_branch'.
echo.

REM --- "В 6 кружок ветки мейн вливается вторая ветка" ---
echo [ETAP 4] Слияние первой боковой ветки в 'main'...
git checkout main >nul 2>&1
git merge --no-ff side_branch -m "Merge side_branch into main (commit 6)" >nul
echo [SUCCESS] 'side_branch' слита в 'main', создан 6-й коммит.
echo.

REM --- "третья ветка в конце... идет влево (в самом верху 1 кружок)" ---
REM Это означает, что вторая боковая ветка сливается в main, создавая 7-й коммит.
echo [ETAP 5] Финальное слияние для завершения графа...
git merge --no-ff feature_branch -m "Merge feature_branch into main (commit 7)" >nul
echo [SUCCESS] 'feature_branch' слита в 'main', создан 7-й коммит.
echo.

REM =================================================================
REM ЗАВЕРШЕНИЕ
REM =================================================================

echo [COMPLETE] Скрипт успешно выполнен!
echo Структура графа построена в точности по вашему описанию.
echo Откройте ваш Git клиент (VS Code, GitKraken и т.д.) для проверки.
echo.
pause