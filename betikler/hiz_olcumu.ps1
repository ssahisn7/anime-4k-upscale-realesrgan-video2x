# realesrgan-ncnn-vulkan hiz olcumu: 48 kareyi farkli -j (yukle:isle:kaydet) ve -t (parca) ayarlariyla isler.
# Her ayar iki kez, sirasi degistirilerek olculur. 48 kareden azi yaniltici cikti.
# Kullanim: powershell -ExecutionPolicy Bypass -File hiz_olcumu.ps1 -Klasor "...\Real-ESRGAN" -Video "...\bolum.mp4"
param([Parameter(Mandatory)][string]$Klasor, [Parameter(Mandatory)][string]$Video, [int]$Baslangic = 300, [int]$Kare = 48)
$t = Join-Path $env:TEMP ("resrgan_olcum_" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory "$t\in", "$t\out" | Out-Null
$ff = "$Klasor\tools\ffmpeg\bin\ffmpeg.exe"; $x = "$Klasor\realesrgan-ncnn-vulkan.exe"
try {
  & $ff -nostdin -v error -ss $Baslangic -i $Video -map 0:v:0 -frames:v $Kare "$t\in\f%04d.png"
  foreach ($c in '1:2:2 0', '2:2:10 0', '2:2:10 0', '1:2:2 0') {
    $j, $tile = $c -split ' '
    Get-ChildItem "$t\out" | Remove-Item
    $s = [Diagnostics.Stopwatch]::StartNew()
    $p = Start-Process $x -ArgumentList "-i `"$t\in`" -o `"$t\out`" -m `"$Klasor\models`" -n realesr-animevideov3 -s 2 -f png -j $j -t $tile" -NoNewWindow -PassThru -RedirectStandardError "$t\hata.txt"
    $null = $p.Handle; $p.WaitForExit()
    $sn = $s.Elapsed.TotalSeconds
    "-j {0,-7} -t {1,-5} {2,6:F1} sn  {3:F3} sn/kare  cikti {4}/{5}" -f $j, $tile, $sn, ($sn / $Kare), (Get-ChildItem "$t\out").Count, $Kare
  }
} finally { Remove-Item $t -Recurse -Force }
