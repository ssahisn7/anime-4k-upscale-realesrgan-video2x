# Video2X ile 2, 3 ya da 4 kat buyutme (4K'ya kadar). Videolari video2x_buyut.bat uzerine surukleyin.
# Birden fazla video birakilirsa ayni anda en fazla 2 tanesi islenir.
# Olcek sorulmasin diye: video2x_buyut.bat -Olcek 4 bolum.mkv   (0 = otomatik)
[CmdletBinding(PositionalBinding = $false)]
param([ValidateSet('0', '2', '3', '4')][string]$Olcek, [Parameter(ValueFromRemainingArguments = $true)][string[]]$Videolar)
$AyniAnda = 2
$kok = $PSScriptRoot
$v2x = "$kok\tools\video2x"; $fp = "$kok\tools\ffmpeg\bin\ffprobe.exe"; $ff = "$kok\tools\ffmpeg\bin\ffmpeg.exe"; $cikti = "$kok\output"; $gunluk = "$cikti\_video2x_gunluk"

function Zamanlar($yol) {
  # Karelerin zamanlari, sirali. Oynaticinin gostermedigi (D isaretli) kareler sayilmaz
  $z = foreach ($s in (& $fp -v error -select_streams v:0 -show_entries packet=pts_time,flags -of csv=p=0 $yol 2>$null)) {
    $p = $s -split ','; if ($p.Count -ge 2 -and $p[1] -notmatch 'D' -and $p[0] -match '^-?[\d.]+$') { [double]$p[0] }
  }
  , @($z | Sort-Object)
}
function SesFarki($yol) {
  # Goruntu ile sesin baslangici arasindaki fark (sn); ses yoksa bos
  $b = foreach ($a in 'v:0', 'a:0') { & $fp -v error -select_streams $a -show_entries stream=start_time -of default=nw=1:nk=1 $yol 2>$null | Select-Object -First 1 }
  if (@($b).Count -eq 2 -and $b[0] -match '^-?[\d.]+$' -and $b[1] -match '^-?[\d.]+$') { [double]$b[0] - [double]$b[1] }
}
function Denetle($k, $c) {
  # Bos donerse saglam. Video2X 6.4.0 videonun en sonundaki birkac kareyi yazmaz (genelde 2), bu kabul edilir;
  # ortadan kayip varsa ayni numarali karelerin zamani tutmaz.
  $eksik = $k.Count - $c.Count
  if ($c.Count -lt 2) { return 'cikti okunamadi' }
  if ($eksik -lt 0 -or $eksik -gt 5) { return "$($c.Count) kare cikti, kaynak $($k.Count) kare" }
  for ($n = 0; $n -lt $c.Count; $n++) {
    if ([math]::Abs(($c[$n] - $c[0]) - ($k[$n] - $k[0])) -gt 0.03) { return "$($n + 1). karede zaman tutmuyor, ortadan kare kaybi olabilir" }
  }
}
function Etiketle($yol, $yeni, $y) {
  # Renk etiketi olmayan videoya etiket ekler, yeniden kodlamaz. Etiketsiz videoda oynatici tahmin eder ve
  # buyutulmus eski (SD) videoda yanilabilir. Kaynak 576 satira kadarsa BT.601, degilse BT.709 varsayilir.
  $m = if ($y -le 576) { 6 } else { 1 }
  & $ff -nostdin -v error -y -i $yol -map 0 -c copy -bsf:v "h264_metadata=matrix_coefficients=${m}:colour_primaries=${m}:transfer_characteristics=$m" $yeni 2>$null
  $LASTEXITCODE -eq 0
}
function Sure($sn) { $t = [TimeSpan]::FromSeconds([math]::Max(0, $sn)); '{0}:{1:00}:{2:00}' -f [int][math]::Floor($t.TotalHours), $t.Minutes, $t.Seconds }

foreach ($g in "$v2x\video2x.exe", $fp, $ff) { if (-not (Test-Path -LiteralPath $g)) { Write-Host "[HATA] Bulunamadi: $g"; exit 1 } }
if (-not $Videolar) { $y = Read-Host 'Videoyu bu pencereye surukleyip Enter a basin'; $Videolar = @($y.Trim().Trim('"')) }
$secim = $Olcek
if (-not $secim) {
  do { $secim = (Read-Host 'Olcek: 2, 3 ya da 4 yazin (Enter = otomatik, 4K ya en yakin)').Trim() } until ($secim -in '', '0', '2', '3', '4')
}
New-Item -ItemType Directory -Force $cikti, $gunluk | Out-Null

$isler = @(); $hatali = 0; $no = 0
foreach ($v in $Videolar) {
  if (-not (Test-Path -LiteralPath $v -PathType Leaf)) { Write-Host "[HATA] Dosya yok: $v"; $hatali++; continue }
  $d = Get-Item -LiteralPath $v
  $y = [int]("$(& $fp -v error -select_streams v:0 -show_entries stream=height -of default=nw=1:nk=1 $d.FullName 2>$null | Select-Object -First 1)" -replace '\D', '')
  if ($y -eq 0) { Write-Host "[HATA] Video okunamadi: $($d.Name)"; $hatali++; continue }
  if ($y -gt 1200) { Write-Host "[HATA] Zaten buyuk (${y}p), atlandi: $($d.Name)"; $hatali++; continue }
  $enCok = if ($y -le 600) { 4 } elseif ($y -le 800) { 3 } else { 2 }   # cikti en fazla 2400 satir
  $kat = if ([int]"0$secim") { [int]$secim } else { $enCok }
  if ($kat -gt $enCok) { Write-Host "[BILGI] ${y}p video icin x$kat fazla buyuk, x$enCok kullanilacak: $($d.Name)"; $kat = $enCok }
  $renk = "$(& $fp -v error -select_streams v:0 -show_entries stream=color_space -of default=nw=1:nk=1 $d.FullName 2>$null | Select-Object -First 1)".Trim()
  $uz = if ($d.Extension -eq '.mkv') { '.mkv' } else { '.mp4' }
  $ad = "$($d.BaseName)_video2x_x$kat"; $son = "$cikti\$ad$uz"
  if (Test-Path -LiteralPath $son) { Write-Host "[ATLANDI] Bu cikti zaten var: $son"; continue }
  if ($isler | Where-Object { $_.Son -eq $son }) { Write-Host "[ATLANDI] Ayni adli video listede: $($d.Name)"; continue }
  Write-Host "Hazirlaniyor: $($d.Name) (${y}p, x$kat)"
  $no++
  $isler += [pscustomobject]@{ No = $no; Ad = $d.Name; Kaynak = $d.FullName; Son = $son; Yarim = "$cikti\$ad.yarim$uz"; Etiketli = "$cikti\$ad.etiket$uz"; Kat = $kat; Satir = $y; Etiketsiz = ($renk -in '', 'unknown'); Zaman = (Zamanlar $d.FullName); Kare = 0; Boy = $d.Length * $(if ($kat -eq 2) { 10 } else { 35 }); Is = $null; Bas = $null; Log = "$gunluk\is$no" }
  $isler[-1].Kare = $isler[-1].Zaman.Count
}
if (-not $isler) { Write-Host 'Islenecek video yok.'; exit 1 }
$bos = (Get-Item -LiteralPath $cikti).PSDrive.Free / 1GB; $gerek = [math]::Ceiling(($isler | Measure-Object Boy -Sum).Sum / 1GB) + 2
if ($bos -lt $gerek) { Write-Host ("[HATA] Disk yetmeyebilir: {0:F0} GB bos, yaklasik {1} GB gerekli." -f $bos, $gerek); exit 1 }

# Is surerken bilgisayar uykuya gecmesin (ekran kapanabilir)
$uyku = Add-Type -Name Guc -Namespace V2x -PassThru -MemberDefinition '[DllImport("kernel32.dll")] public static extern uint SetThreadExecutionState(uint f);'
$null = $uyku::SetThreadExecutionState([uint32]2147483649)

Write-Host "`n$($isler.Count) video, ayni anda en fazla $AyniAnda. Bu pencereyi kapatmayin.`n"
$sira = [Collections.Queue]::new(@($isler)); $acik = @(); $tamam = 0; $sonYazi = Get-Date
while ($sira.Count -or $acik) {
  while ($sira.Count -and $acik.Count -lt $AyniAnda) {
    $i = $sira.Dequeue()
    $arg = "-i `"$($i.Kaynak)`" -o `"$($i.Yarim)`" -p realesrgan -s $($i.Kat) --realesrgan-model realesr-animevideov3 -c libx264 -e crf=16 -e preset=medium"
    $i.Is = Start-Process "$v2x\video2x.exe" -ArgumentList $arg -WorkingDirectory $v2x -NoNewWindow -PassThru -RedirectStandardOutput "$($i.Log).txt" -RedirectStandardError "$($i.Log).hata.txt"
    $null = $i.Is.Handle; $i.Bas = Get-Date; $acik += $i
    Write-Host "[BASLADI] $($i.No). $($i.Ad) ($($i.Kare) kare)"
  }
  Start-Sleep 2
  foreach ($i in @($acik | Where-Object { $_.Is.HasExited })) {
    $gecen = ((Get-Date) - $i.Bas).TotalSeconds; $kod = $i.Is.ExitCode
    $c = if (Test-Path -LiteralPath $i.Yarim) { Zamanlar $i.Yarim } else { @() }
    $n = @($c).Count; $sorun = if ($kod -ne 0) { "Video2X hata verdi (kod $kod)" } else { Denetle $i.Zaman $c }
    if (-not $sorun) {
      $notu = ''
      if ($i.Etiketsiz) {
        $oldu = (Etiketle $i.Yarim $i.Etiketli $i.Satir) -and -not (Denetle $i.Zaman (Zamanlar $i.Etiketli))
        if ($oldu) { Move-Item -LiteralPath $i.Etiketli -Destination $i.Yarim -Force; $notu = "        Kaynakta renk etiketi yoktu, $(if ($i.Satir -le 576) { 'BT.601' } else { 'BT.709' }) varsayilip eklendi." }
        else { Remove-Item -LiteralPath $i.Etiketli -ErrorAction SilentlyContinue; $notu = '        [UYARI] Renk etiketi eklenemedi; renkler bazi oynaticilarda hafif farkli gorunebilir.' }
      }
      Move-Item -LiteralPath $i.Yarim -Destination $i.Son
      Write-Host "[TAMAM] $($i.No). $($i.Son)`n        $n kare, kaynak $($i.Kare) kare, sure $(Sure $gecen)"; $tamam++
      if ($notu) { Write-Host $notu }
      if ($n -lt $i.Kare) { Write-Host ("        En sondaki {0} kare yok ({1:F2} sn): Video2X'in bilinen kusuru, gozle fark edilmez." -f ($i.Kare - $n), ($i.Zaman[-1] - $i.Zaman[$n - 1])) }
      $s1 = SesFarki $i.Kaynak; $s2 = SesFarki $i.Son
      if ($null -ne $s1 -and ($null -eq $s2 -or [math]::Abs($s1 - $s2) -gt 0.1)) { Write-Host '        [UYARI] Ses yok ya da kaymis olabilir, izleyip kontrol edin.' }
    } else {
      Write-Host "[HATA] $($i.No). $($i.Ad): $sorun`n       Yarim dosya: $($i.Yarim)`n       Gunluk: $($i.Log).txt"; $hatali++
    }
  }
  $acik = @($acik | Where-Object { -not $_.Is.HasExited })
  if ($acik -and ((Get-Date) - $sonYazi).TotalSeconds -ge 60) {
    $sonYazi = Get-Date
    foreach ($i in $acik) {
      $m = [regex]::Matches((Get-Content "$($i.Log).txt", "$($i.Log).hata.txt" -Tail 3 -EA 0) -join ' ', 'frame=(\d+)/')
      $gecen = ((Get-Date) - $i.Bas).TotalSeconds
      if ($m.Count) { $k = [int]$m[$m.Count - 1].Groups[1].Value; if ($k -gt 0) { Write-Host ("  {0}. video: %{1:F0}, kalan yaklasik {2}" -f $i.No, (100 * $k / $i.Kare), (Sure ($gecen / $k * ($i.Kare - $k)))) } }
      else { Write-Host "  $($i.No). video isleniyor, gecen $(Sure $gecen)" }
    }
  }
}
$null = $uyku::SetThreadExecutionState([uint32]2147483648)
Write-Host "`nBitti: $tamam tamam, $hatali hatali. Ciktilar: $cikti"
if ($hatali) { exit 1 }
