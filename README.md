# Anime 4K büyütme denemeleri (RX 9070 XT)

1080p anime bölümünü Real-ESRGAN ile 4K'ya büyütme denemelerinin kaydı: ne denendi, ne bozuldu, nasıl düzeldi, ne kadar sürdü.

**Sistem:** Radeon RX 9070 XT 16 GB · Ryzen 5 7500F (6/12) · 32 GB RAM · Windows 11
**Program:** `realesrgan-ncnn-vulkan` 20220424 (Vulkan) + FFmpeg
**Ayar:** model `realesr-animevideov3`, ölçek 2 (1920x1080 → 3840x2160), x264 medium CRF 16

## Öncesi ve sonrası

![Yüz detayı](kareler/karsilastirma/detay-yuz.jpg)
![Yazı detayı](kareler/karsilastirma/detay-yazi.jpg)

Dört sürüm yan yana (kaynak, eski betik, yeni betik, Anizium 4K):

![Önlük](kareler/karsilastirma/onluk.jpg)
![Market](kareler/karsilastirma/market.jpg)
![Teras](kareler/karsilastirma/teras.jpg)
![Kapı](kareler/karsilastirma/kapi.jpg)

Tam boy kareler: [önce (1080p)](kareler/once) · [sonra (4K)](kareler/sonra). "Yeni betik" kareleri, düzeltilmiş ayarlarla tek tek üretildi; tam bölüm yeni betikle henüz işlenmedi.

## Bulunan hatalar

| Belirti | Neden | Çözüm |
|---|---|---|
| Kırmızılar turuncuya kayıyor | PNG → video dönüşümü BT.601 ile ve etiketsiz yapılıyordu | Çıktı BT.709 yazılıp etiketleniyor |
| ~40 sn'de bir aynı kare iki kez | 20 sn'lik parça 479,52 kare ediyor, sınırdaki kare iki parçaya da giriyor (34.391 / 34.357 kare) | Parçalar kare numarasına göre bölünüyor |
| İlk denemede video 17:01'de bitti | 53. parça bozuktu (`moov atom not found`), betik fark etmeden `[TAMAM]` yazdı | Her parça ve son dosya kare sayısıyla doğrulanıyor |
| 17:01'de 23 kare eksik | İş, tekrarlı kareler de sayılarak ileriden sürdürüldü | Tekrarlı kare kalmadı; yarıda kalan iş baştan yapılmalı |

Düzeltilmiş betik 1000 karelik klipte denendi: 1000/1000 kare, sıra doğru, renk kaynakla uyumlu.

**Anizium 4K:** Renkleri 1080p kaynağa göre %15-18 daha doygun, ton kayması yok (8 kare ölçümü). Kaynak bir fansub sürümü olduğu için resmi yayınla karşılaştırılmadan kesin sayılmaz.

## Süre

24 dakikalık bölüm (34.357 kare), eski betikle ölçülen: 20 sn'lik parça başına ~152 sn, **toplam ~3 saat**.

| Aşama (20 sn'lik parça) | Süre | Pay |
|---|---|---|
| Kare çıkarma | ~11 sn | %7 |
| Model + 4K PNG yazma | ~120 sn | %78 |
| 4K x264 encode | ~22 sn | %14 |

Model aşaması ölçümü (48 kare, 1080p → 4K; ilk iki satır 6 turun ortalaması, tur farkı en fazla 0,005; diğerleri tek tur; [betikler/hiz_olcumu.ps1](betikler/hiz_olcumu.ps1) ile tekrarlanabilir):

| `-j` | `-t` | sn/kare |
|---|---|---|
| `1:2:2` (varsayılan) | otomatik | 0,238 |
| `2:2:10` | otomatik | 0,203 |
| `4:4:12` | otomatik | 0,199 |
| `4:4:12`, JPG çıktı | otomatik | 0,193 |
| `2:2:10` | 480 | 0,196 |
| `2:2:10` | 1100 | 0,218 |
| `2:2:10` | 2000 | 0,237 |

- `-j 2:2:10` model aşamasını yaklaşık %15 kısaltıyor: bölüm başına ~20 dakika (hesap, tam bölümde ölçülmedi). 24 karelik kısa denemede fark görünmedi. Betiğe henüz eklenmedi.
- JPG'ye geçmek ve daha çok iş parçacığı neredeyse fark etmiyor; kalan sınır ekran kartının hesabı.

## Linux'ta 3 saatten kısa sürer mi?

**Aynı programla kesin söylenemiyor; belirgin bir kısalma beklemek için kanıt yok.** RX 9070 XT'de bu modelin Windows/Linux karşılaştırmasını bulamadım, Linux'ta da ölçmedim.

- Sürenin ~%78'i ekran kartı aşaması. Linux, sürücü (RADV) farkı kadar kazandırabilir ya da kaybettirebilir.
- Asıl aday eski program: 2022 derlemesi. [Video2X'te bir kullanıcı](https://github.com/k4yt3x/video2x/issues/1508) RX 9070 XT ile aynı model ve x2 ölçekte ~17 kare/sn bildiriyor. Çözünürlük ve işletim sistemi yazmıyor, doğrulanmadı. 1080p için geçerliyse bölüm ~35 dakika eder.
- Yayımlanmış bir [Windows/Linux karşılaştırması](https://dev.to/nefayran/real-cugan-on-linux-vs-windows-same-flags-two-nvidia-gpus-ssim-09977-4ea8) farklı NVIDIA kartlarla yapılmış, hız için kullanılamaz.

**Denenecek sıra:** (1) `-j 2:2:10`, (2) Windows'ta güncel Video2X ile kısa klip, (3) gerekirse Linux canlı USB'de aynı klip.

## Kullanım

`betikler/video_buyut.bat` dosyasını Real-ESRGAN klasörüne koy (yanında `realesrgan-ncnn-vulkan.exe`, `models\`, `tools\ffmpeg\bin\`), videoyu üzerine sürükle: model `1`, ölçek `2`, süre `0`. Sonda iki kare sayısı aynı olmalı. `video_buyut.eski.bat` yalnız karşılaştırma için duruyor.

Kareler "Super no Ura de Yani Suu Futari" 1. bölümünden, kişisel teknik karşılaştırma içindir; hakları sahiplerine aittir.
