@echo off
echo ========================================================
echo Building the app...
echo ========================================================
call flutter build apk --debug

echo.
echo ========================================================
echo Moving APK to safe TEMP path...
echo ========================================================
copy /Y "build\app\outputs\flutter-apk\app-debug.apk" "%TEMP%\RedlineTemp.apk"

echo.
echo ========================================================
echo Installing and launching on your phone with Hot Reload...
echo ========================================================
call flutter run --use-application-binary="%TEMP%\RedlineTemp.apk"
