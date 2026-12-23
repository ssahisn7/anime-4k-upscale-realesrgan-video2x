@echo off
setlocal EnableExtensions
title Real-ESRGAN - Video Buyut
set "DIR=%~dp0"
set "EXE=%DIR%realesrgan-ncnn-vulkan.exe"
set "FF=%DIR%tools\ffmpeg\bin\ffmpeg.exe"
set "FP=%DIR%tools\ffmpeg\bin\ffprobe.exe"
set "CHUNKSEC=20"
if not exist "%DIR%output" mkdir "%DIR%output"

if not exist "%EXE%" (
  echo [HATA] realesrgan-ncnn-vulkan.exe bulunamadi: "%EXE%"
  pause
  exit /b 1
)
if not exist "%FF%" (
  echo [HATA] ffmpeg bulunamadi: "%FF%"
  pause
  exit /b 1
)

set "FILE=%~1"
if not defined FILE set /p "FILE=Video dosyasini buraya surukleyip birakin veya yolunu yapistirin: "
set "FILE=%FILE:"=%"
if not exist "%FILE%" (
  echo [HATA] Dosya bulunamadi: "%FILE%"
  pause
  exit /b 1
)

rem --- Video bilgisi (fps ve sure) ---
set "FPS="
"%FP%" -v error -select_streams v:0 -show_entries stream=r_frame_rate -of csv=p=0 "%FILE%" > "%DIR%output\_fps.tmp" 2>nul <nul
if exist "%DIR%output\_fps.tmp" set /p "FPS="<"%DIR%output\_fps.tmp"
if exist "%DIR%output\_fps.tmp" del /q "%DIR%output\_fps.tmp"
if not defined FPS (
  echo [HATA] Video bilgisi okunamadi.
  pause
  exit /b 1
)
set "DUR="
"%FP%" -v error -show_entries format=duration -of csv=p=0 "%FILE%" > "%DIR%output\_dur.tmp" 2>nul <nul
if exist "%DIR%output\_dur.tmp" set /p "DUR="<"%DIR%output\_dur.tmp"
if exist "%DIR%output\_dur.tmp" del /q "%DIR%output\_dur.tmp"
set "FPSNUM=0"
set "FPSDEN=1"
for /f "tokens=1,2 delims=/" %%A in ("%FPS%") do (
  set "FPSNUM=%%A"
  set "FPSDEN=%%B"
)
if not defined FPSDEN set "FPSDEN=1"
rem --- Renk: 4K/HD cikti BT.709 olarak yazilir ve etiketlenir ---
set "CSP="
"%FP%" -v error -select_streams v:0 -show_entries stream=color_space -of csv=p=0 "%FILE%" > "%DIR%output\_csp.tmp" 2>nul <nul
if exist "%DIR%output\_csp.tmp" set /p "CSP="<"%DIR%output\_csp.tmp"
if exist "%DIR%output\_csp.tmp" del /q "%DIR%output\_csp.tmp"
set "VH=0"
"%FP%" -v error -select_streams v:0 -show_entries stream=height -of csv=p=0 "%FILE%" > "%DIR%output\_vh.tmp" 2>nul <nul
if exist "%DIR%output\_vh.tmp" set /p "VH="<"%DIR%output\_vh.tmp"
if exist "%DIR%output\_vh.tmp" del /q "%DIR%output\_vh.tmp"
rem Kaynakta renk etiketi yoksa: 720p ve ustu BT.709 kabul edilir
set "INMAT=auto"
if not defined CSP set "CSP=unknown"
if "%CSP%"=="unknown" if %VH% GEQ 720 set "INMAT=bt709"
set "INVF=scale=in_color_matrix=%INMAT%"
set "OUTVF=scale=out_color_matrix=bt709:out_range=tv:flags=bicubic+accurate_rnd+full_chroma_int,format=yuv420p,setparams=colorspace=bt709:color_primaries=bt709:color_trc=bt709:range=tv"
set /a FPSINT=FPSNUM/FPSDEN
if %FPSINT% LSS 1 set "FPSINT=1"

echo.
echo Video: "%FILE%"
echo FPS  : %FPS%   Sure: %DUR% sn
echo.
echo Model secin:
echo   [1] Anime video (hizli kucuk model) - realesr-animevideov3  (onerilen)
echo       - 1080p'yi 4K (3840x2160) yapmak icin: model 1 + olcek 2
echo   [2] Anime yuksek kalite (yavas)     - realesrgan-x4plus-anime (sadece x4)
echo   [3] Genel / canli cekim (cok yavas) - realesrgan-x4plus       (sadece x4)
set "CH=1"
set /p "CH=Secim [1/2/3, varsayilan 1]: "
set "MODEL=realesr-animevideov3"
if "%CH%"=="2" set "MODEL=realesrgan-x4plus-anime"
if "%CH%"=="3" set "MODEL=realesrgan-x4plus"

set "SC=4"
if "%MODEL%"=="realesr-animevideov3" set "SC=2"
set "SCDEF=%SC%"
set /p "SC=Olcek [2/3/4, varsayilan %SCDEF%]: "
if not defined SC set "SC=%SCDEF%"
if not "%MODEL%"=="realesr-animevideov3" set "SC=4"
if not "%MODEL%"=="realesr-animevideov3" echo Not: Bu model yalnizca x4 destekler.
set "SCOK=0"
if "%SC%"=="2" set "SCOK=1"
if "%SC%"=="3" set "SCOK=1"
if "%SC%"=="4" set "SCOK=1"
if "%SCOK%"=="0" (
  echo [HATA] Gecersiz olcek: %SC%
  pause
  exit /b 1
)

echo.
echo Sure secin. Ilk deneme icin 5-10 saniye yeterlidir; tum video icin 0 yazin.
set "SECS=10"
set /p "SECS=Kac saniye islensin? [0 = tum video, varsayilan 10]: "
if not defined SECS set "SECS=10"
echo %SECS%| findstr /r "^[0-9][0-9]*$" >nul
if errorlevel 1 (
  echo [HATA] Gecersiz sure: %SECS%
  pause
  exit /b 1
)

set "TMPIN=%DIR%output\_tmp_frames_in"
set "TMPOUT=%DIR%output\_tmp_frames_out"
set "CHUNKDIR=%DIR%output\_tmp_chunks"
for %%F in ("%FILE%") do set "BASE=%%~nF"

if "%SECS%"=="0" goto :full_video

rem ============ KISA TEST (ilk N saniye, tek seferde) ============
set "TARG=-t %SECS%"
set "RESULT=%DIR%output\%BASE%_%MODEL%_x%SC%_ilk%SECS%sn.mp4"
if exist "%TMPIN%" rmdir /s /q "%TMPIN%"
if exist "%TMPOUT%" rmdir /s /q "%TMPOUT%"
mkdir "%TMPIN%"
mkdir "%TMPOUT%"
echo.
echo [1/3] Kareler cikariliyor... (ilk %SECS% sn)
"%FF%" -nostdin -hide_banner -loglevel error -y -i "%FILE%" %TARG% -map 0:v:0 -fps_mode passthrough -vf "%INVF%" "%TMPIN%\frame%%08d.png" <nul
if errorlevel 1 goto :fail
echo [2/3] Yapay zeka modeli calisiyor... (%MODEL%, x%SC%)
"%EXE%" -i "%TMPIN%" -o "%TMPOUT%" -n %MODEL% -s %SC% -f png 2>&1 | findstr /v /c:"%%"
if errorlevel 1 goto :fail
echo [3/3] Kareler videoya birlestiriliyor...
"%FF%" -nostdin -hide_banner -loglevel error -y -framerate %FPS% -i "%TMPOUT%\frame%%08d.png" -i "%FILE%" -map 0:v:0 -map 1:a:0? %TARG% -vf "%OUTVF%" -c:v libx264 -preset medium -crf 16 -c:a copy -movflags +faststart "%RESULT%" <nul
if errorlevel 1 goto :fail
rmdir /s /q "%TMPIN%"
rmdir /s /q "%TMPOUT%"
echo.
echo [TAMAM] Video olusturuldu: "%RESULT%"
pause
exit /b 0

rem ============ TUM VIDEO (20 sn'lik parcalar halinde) ============
:full_video
if not defined DUR (
  echo [HATA] Video suresi okunamadi.
  pause
  exit /b 1
)
set "DURINT=0"
for /f "tokens=1 delims=." %%D in ("%DUR%") do set "DURINT=%%D"
rem Parcalar SANIYEYE gore degil KARE NUMARASINA gore bolunur. 23.976 fps'te 20 sn
rem tam kare sayisi etmez; saniyeye gore bolununce sinirdaki kareler iki kez aliniyordu.
echo Kaynaktaki kareler sayiliyor...
set "SRCFR=0"
"%FP%" -v error -select_streams v:0 -count_packets -show_entries stream=nb_read_packets -of csv=p=0 "%FILE%" > "%DIR%output\_src.tmp" 2>nul <nul
if exist "%DIR%output\_src.tmp" set /p "SRCFR="<"%DIR%output\_src.tmp"
if exist "%DIR%output\_src.tmp" del /q "%DIR%output\_src.tmp"
set /a SRCFR=SRCFR+0
if %SRCFR% LSS 1 (
  echo [HATA] Kaynaktaki kare sayisi okunamadi.
  pause
  exit /b 1
)
set /a CHUNKFR=FPSINT*CHUNKSEC
set /a NCH=(SRCFR+CHUNKFR-1)/CHUNKFR
set "RESULT=%DIR%output\%BASE%_%MODEL%_x%SC%.mp4"
echo.
echo Tam video islenecek: %DURINT% sn, %SRCFR% kare, %NCH% parca (%CHUNKFR% karelik).
echo Kareler her parca sonunda silinir; gecici disk ihtiyaci ~5 GB.
if exist "%TMPIN%" rmdir /s /q "%TMPIN%"
if exist "%TMPOUT%" rmdir /s /q "%TMPOUT%"
if exist "%CHUNKDIR%" rmdir /s /q "%CHUNKDIR%"
mkdir "%TMPIN%"
mkdir "%TMPOUT%"
mkdir "%CHUNKDIR%"
type nul > "%CHUNKDIR%\list.txt"
set /a IDX=0
set "TOTALFR=0"

:chunk_loop
if %IDX% GEQ %NCH% goto :chunks_join
set /a CNUM=IDX+1
set /a FIRSTFR=IDX*CHUNKFR
set /a EXPFR=SRCFR-FIRSTFR
if %EXPFR% GTR %CHUNKFR% set "EXPFR=%CHUNKFR%"
rem Yarim kare oncesine git: yuvarlama hicbir zaman yanlis kareyi secemez
set "START="
if %IDX% EQU 0 set "START=0"
if not defined START for /f %%T in ('powershell -NoProfile -Command "[string]::Format([Globalization.CultureInfo]::InvariantCulture,'{0:F6}',([double]%FIRSTFR%-0.5)*%FPSDEN%/%FPSNUM%)"') do set "START=%%T"
if not defined START goto :fail
echo.
echo === Parca %CNUM%/%NCH%  (ilk kare: %FIRSTFR%, video baslangici: %START% sn) ===
echo [1/3] Kareler cikariliyor...
"%FF%" -nostdin -hide_banner -loglevel error -y -ss %START% -i "%FILE%" -map 0:v:0 -frames:v %CHUNKFR% -fps_mode passthrough -vf "%INVF%" "%TMPIN%\frame%%08d.png" <nul
if errorlevel 1 goto :fail
set "NFR=0"
for /f %%C in ('dir /b /a-d "%TMPIN%\*.png" 2^>nul ^| find /c /v ""') do set "NFR=%%C"
if "%NFR%"=="%EXPFR%" goto :count_ok
rem Yalniz son parcada kucuk fark olabilir (kaynagin sonu bozuk/kesik ise)
if not "%CNUM%"=="%NCH%" (
  echo [HATA] Eksik kare: %NFR% cikti, beklenen %EXPFR%.
  goto :fail
)
echo   Uyari: son parcada %NFR% kare cikti, beklenen %EXPFR%.
if "%NFR%"=="0" goto :chunk_next
:count_ok
echo [2/3] Yapay zeka modeli calisiyor... (%MODEL%, x%SC%, %NFR% kare)
"%EXE%" -i "%TMPIN%" -o "%TMPOUT%" -n %MODEL% -s %SC% -f png > "%CHUNKDIR%\_model.log" 2>&1 <nul
set "MODELRC=%ERRORLEVEL%"
findstr /v /c:"%%" "%CHUNKDIR%\_model.log"
if not "%MODELRC%"=="0" goto :fail
set "NOUT=0"
for /f %%C in ('dir /b /a-d "%TMPOUT%\*.png" 2^>nul ^| find /c /v ""') do set "NOUT=%%C"
if not "%NOUT%"=="%NFR%" (
  echo [HATA] Model cikti sayisi uyumsuz: %NOUT% / %NFR%
  goto :fail
)
echo [3/3] Parca encode ediliyor...
set "ENCOK=0"
:encode_retry
"%FF%" -nostdin -hide_banner -loglevel error -y -framerate %FPS% -i "%TMPOUT%\frame%%08d.png" -vf "%OUTVF%" -c:v libx264 -preset medium -crf 16 "%CHUNKDIR%\chunk_%CNUM%.mp4" <nul
if errorlevel 1 goto :encode_bad
set "CHKFR="
"%FP%" -v error -select_streams v:0 -count_packets -show_entries stream=nb_read_packets -of csv=p=0 "%CHUNKDIR%\chunk_%CNUM%.mp4" > "%CHUNKDIR%\_chk.tmp" 2>nul <nul
if exist "%CHUNKDIR%\_chk.tmp" set /p "CHKFR="<"%CHUNKDIR%\_chk.tmp"
del /q "%CHUNKDIR%\_chk.tmp" 2>nul
if "%CHKFR%"=="%NFR%" goto :encode_ok
:encode_bad
set /a ENCOK+=1
if %ENCOK% GEQ 2 goto :fail
echo   Uyari: encode dogrulanamadi, tekrar deneniyor...
del /q "%CHUNKDIR%\chunk_%CNUM%.mp4" 2>nul
goto :encode_retry
:encode_ok
echo file 'chunk_%CNUM%.mp4'>>"%CHUNKDIR%\list.txt"
set /a TOTALFR+=NFR
del /q "%TMPIN%\*.png" "%TMPOUT%\*.png" "%CHUNKDIR%\_model.log"

:chunk_next
set /a IDX=IDX+1
goto :chunk_loop

:chunks_join
echo.
echo Parcalar birlestiriliyor...
pushd "%CHUNKDIR%"
"%FF%" -nostdin -hide_banner -loglevel error -y -f concat -safe 0 -i list.txt -c copy video_only.mp4 <nul
set "CONCATRC=%ERRORLEVEL%"
popd
if not "%CONCATRC%"=="0" goto :fail_keep
set "VIDFR="
"%FP%" -v error -select_streams v:0 -count_packets -show_entries stream=nb_read_packets -of csv=p=0 "%CHUNKDIR%\video_only.mp4" > "%CHUNKDIR%\_chk.tmp" 2>nul <nul
if exist "%CHUNKDIR%\_chk.tmp" set /p "VIDFR="<"%CHUNKDIR%\_chk.tmp"
del /q "%CHUNKDIR%\_chk.tmp" 2>nul
if not "%VIDFR%"=="%TOTALFR%" (
  echo [HATA] Birlestirme eksik/bozuk: %VIDFR% kare, beklenen %TOTALFR%.
  goto :fail_keep
)
echo Ses ekleniyor...
"%FF%" -nostdin -hide_banner -loglevel error -y -i "%CHUNKDIR%\video_only.mp4" -i "%FILE%" -map 0:v:0 -map 1:a:0 -c copy -movflags +faststart "%RESULT%" <nul
if errorlevel 1 (
  echo Ses kopyalanamadi; AAC olarak ekleniyor...
  "%FF%" -nostdin -hide_banner -loglevel error -y -i "%CHUNKDIR%\video_only.mp4" -i "%FILE%" -map 0:v:0 -map 1:a:0 -c:v copy -c:a aac -b:a 256k -movflags +faststart "%RESULT%" <nul
  if errorlevel 1 goto :fail_keep
)
set "FINALFR="
"%FP%" -v error -select_streams v:0 -count_packets -show_entries stream=nb_read_packets -of csv=p=0 "%RESULT%" > "%CHUNKDIR%\_chk.tmp" 2>nul <nul
if exist "%CHUNKDIR%\_chk.tmp" set /p "FINALFR="<"%CHUNKDIR%\_chk.tmp"
del /q "%CHUNKDIR%\_chk.tmp" 2>nul
if not "%FINALFR%"=="%TOTALFR%" (
  echo [HATA] Nihai video dogrulanamadi: %FINALFR% kare, beklenen %TOTALFR%.
  echo        Bozuk sonuc siliniyor; parcalar saklaniyor.
  del /q "%RESULT%" 2>nul
  goto :fail_keep
)
rmdir /s /q "%TMPIN%"
rmdir /s /q "%TMPOUT%"
rmdir /s /q "%CHUNKDIR%"
echo.
echo [TAMAM] Video olusturuldu ve dogrulandi (%TOTALFR% kare, kaynak %SRCFR% kare): "%RESULT%"
pause
exit /b 0

:fail_keep
echo.
echo [HATA] Islem basarisiz oldu. Tamamlanan parcalar silinmedi:
echo        "%CHUNKDIR%"
echo        Gecici kare klasorleri siliniyor...
if exist "%TMPIN%" rmdir /s /q "%TMPIN%"
if exist "%TMPOUT%" rmdir /s /q "%TMPOUT%"
pause
exit /b 1

:fail
echo.
echo [HATA] Islem basarisiz oldu. AMD surucunuzun guncel oldugundan emin olun.
echo        Gecici kare klasorleri siliniyor; tamamlanan parcalar (varsa) saklanir.
if exist "%TMPIN%" rmdir /s /q "%TMPIN%"
if exist "%TMPOUT%" rmdir /s /q "%TMPOUT%"
pause
exit /b 1
