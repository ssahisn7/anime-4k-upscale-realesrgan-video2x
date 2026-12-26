$ErrorActionPreference='Stop'; $ProgressPreference='SilentlyContinue'
$py="$PSScriptRoot\tools\python"
if(Test-Path "$py\python.exe"){ Write-Host "Zaten kurulu: $py"; exit 0 }
[Net.ServicePointManager]::SecurityProtocol='Tls12'
$gecici=Join-Path $env:TEMP ("directml_kur_"+[guid]::NewGuid().ToString('N')); New-Item -ItemType Directory $gecici | Out-Null
$liste=@(
 @{Ad='python.zip';Url='https://www.python.org/ftp/python/3.12.10/python-3.12.10-embed-amd64.zip';Ozet='4acbed6dd1c744b0376e3b1cf57ce906f9dc9e95e68824584c8099a63025a3c3';Yer='.'},
 @{Ad='onnxruntime.zip';Url='https://files.pythonhosted.org/packages/88/ea/33814eb0ec96775eda4c1d30b0d86e91d7d2cd0d84c66d3915aef0e06fa3/onnxruntime_directml-1.24.4-cp312-cp312-win_amd64.whl';Ozet='f2ecb68b7b7b259d2ef3112ae760149f9b5a1e7c0fbb73d539da6250a648a614';Yer='paketler'},
 @{Ad='numpy.zip';Url='https://files.pythonhosted.org/packages/d1/71/b1ce51834c21020d189332979d38ba7350eb6cd7ca8c8ec424a663b0ca6f/numpy-2.5.5-cp312-cp312-win_amd64.whl';Ozet='919eb420662b0b4ba34889df503f3d5329775b0c1d5f7e5f5af4fba8315b1e30';Yer='paketler'})
try{
 foreach($x in $liste){
  Write-Host "Indiriliyor: $($x.Url.Split('/')[-1])"
  Invoke-WebRequest -UseBasicParsing $x.Url -OutFile "$gecici\$($x.Ad)"
  if((Get-FileHash "$gecici\$($x.Ad)" -Algorithm SHA256).Hash -ne $x.Ozet){ throw "SHA-256 tutmuyor: $($x.Url)" }
  Expand-Archive "$gecici\$($x.Ad)" (Join-Path "$gecici\python" $x.Yer) -Force
 }
 Set-Content "$gecici\python\python312._pth" "python312.zip`n.`npaketler" -Encoding ascii
 New-Item -ItemType Directory (Split-Path $py) -Force | Out-Null
 Move-Item "$gecici\python" $py
 & "$py\python.exe" -c "import onnxruntime as o; assert 'DmlExecutionProvider' in o.get_available_providers()"
 if($LASTEXITCODE){ throw 'DirectML acilamadi. Visual C++ 2015-2022 (x64) paketi eksik olabilir.' }
 Write-Host "Kuruldu: $py"
} finally { Remove-Item -LiteralPath $gecici -Recurse -Force }
