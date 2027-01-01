# Anime'yi yapay zekâyla 4K'ya büyütme: DirectML ile 24 dakikalık bölüm 16,6 dakikada (Real-ESRGAN, Video2X, RX 9070 XT)

**Türkçe** | [English](README.en.md)

1080p anime bölümünü ev bilgisayarında, **kendi süresinden kısa sürede** 4K yapan sürükle-bırak Windows aracı: aynı modelle Video2X'ten **5,3 kat hızlı**, görüntü gözle aynı. Yanında 396p, 464p, 720p ve 1080p kaynaklarla yapılan bütün testler: gerçek ölçümler, öncesi/sonrası kareler ve karşılaşılan hatalar.

[![24 dakikalık bölüm: Real-ESRGAN programı ~3 saat, Video2X ~1 saat 25 dakika, 2 Video2X ve tekrar atlama ~35 dakika, DirectML atlamadan ~24 dakika, DirectML ve tekrar atlama 16,6 dakika](kareler/sure-tr.svg)](#directml-aracı-24-dakikalık-bölüm-166-dakikada)

**Ne bulabilirsin?**
- **En hızlı yol:** [DirectML aracı](#directml-aracı-24-dakikalık-bölüm-166-dakikada), neden hızlı olduğu ve [nasıl kurulacağı](#en-hızlısı-directml).
- **Hangi ölçek?** Düşük çözünürlüklü kaynaklarda [x2, x3 ve x4 karşılaştırması](#düşük-çözünürlüklü-kaynak-naruto-704464-25-karesn).
- **Windows mu Linux mu?** [Aynı bilgisayarda ölçüm](#linux-daha-hızlı-mı): Windows ~%15 önde.
- **Bulut kartı değer mi?** [Google Colab A100, L4 ve T4 sonuçları](#google-colab-denemesi) ve [A100'de bütün modeller](#bütün-modeller-a100).
- **Diğer betikler:** [Video2X ve eski yol](#video2x).

**Test sistemi:** Radeon RX 9070 XT 16 GB · Ryzen 5 7500F (6/12) · 32 GB RAM · Windows 11 ve Ubuntu 26.04 (çift açılış)
**Programlar:** Video2X 6.4.0 ve `realesrgan-ncnn-vulkan` 20220424 (Vulkan), FFmpeg ([indirme bağlantıları](#kullanım))
**Model:** `realesr-animevideov3`, çıktı x264 medium CRF 16

## DirectML aracı: 24 dakikalık bölüm 16,6 dakikada

RX 9070 XT ile 23 dk 53 sn'lik 1080p bölüm **16,6 dakikada** 4K oldu: **34,5 kare/sn**, yani videonun kendi hızının 1,4 katı. 34357 karenin hepsi yerinde, ses kaynakla birebir aynı.

**Hemen dene** ([ayrıntılı kullanım](#en-hızlısı-directml)):
1. [betikler/directml](betikler/directml) klasörünü indir, FFmpeg'i `tools\ffmpeg\bin` içine koy.
2. Bir kez `directml_kur.bat` çalıştır.
3. Videoyu `directml_buyut.bat` üzerine sürükle.

### Ne kadar hızlı?

Dört yöntem aynı 5 dakikalık bölümde (7193 kare), aynı model (`realesr-animevideov3`) ve aynı kayıt ayarıyla (x264 medium CRF 16), video kaydı dahil, 1080p → 4K:

| Yöntem | Süre | kare/sn | Hız |
|---|---|---|---|
| Video2X | 17 dk 40 sn | 6,8 | 1x |
| Tekrar atlama + aynı anda 2 Video2X (`video2x_hizli.ps1`) | 7 dk 24 sn | 16,2 | 2,4x |
| DirectML aracı, tekrar atlama **kapalı** (her kare büyütülür) | 5 dk 5 sn | 23,7 | 3,5x |
| **DirectML aracı, tekrar atlama açık** (`directml_buyut.bat`) | **3 dk 20 sn** | **36,0** | **5,3x** |

Diğer kaynaklar, DirectML aracıyla:

| Kaynak | Çıktı | kare/sn | Ölçülen uzunluk |
|---|---|---|---|
| 1080p, tam bölüm | 3840×2160 (x2) | **34,5** | 24 dk |
| 1080p, canlı renk açık | 3840×2160 (x2) | 35,1 | 3 dk |
| 720p, tam bölüm (Bleach 202) | 3840×2160 (x3) | **26,6** | 24 dk 15 sn, **21,9 dakikada** bitti |
| 480p, tam bölüm (Bleach 48) | 2560×1920 (x4) | **45,5** | 23 dk 13 sn, **12,2 dakikada** bitti |
| 1080p → **8K** (deneme, aşağıda) | 7680×4320 (x4) | 19,8 | 1 dk |
| 720p | 3840×2160 (x3) | 32,7 | 12 sn |
| 396p | 2816×1584 (x4) | 57,6 | 12 sn |

Hız, tekrar eden kare sayısına göre değişir: Bleach 202'de karelerin %75'i, Bleach 48'de %71'i büyütüldü, kalanı tekrar olduğu için atlandı. 480p kaynak 4:3 olduğundan x4 çıktısı tam 4K değil, 2560×1920. 12 saniyelik kliplerde açılış süresi hızı düşürür, sahne de bütün bölümü temsil etmeyebilir. Her kareyi büyütmek istersen 24 dakikalık bölüm ~24 dakika sürer (5 dakikalık ölçümden hesap), yani aşağı yukarı videonun kendi süresi kadar.

### Bir sezon art arda: 14 bölüm, 4 saat 5 dakika

*Miss Kobayashi's Dragon Maid* 1. sezon, her biri ~24 dakikalık 14 bölüm, DirectML aracıyla sırayla büyütüldü. Kaynak dosyalar karışık çözünürlükteydi. Tekrar atlama ve %20 canlı renk açık, kayıt x264 medium CRF 16:

| Kaynak | Bölüm sayısı | Çıktı | Bölüm başına süre | kare/sn | Ortalama boyut |
|---|---|---|---|---|---|
| 1080p | 5 | 3840×2160 (x2) | **18,6 dk** (17,9-19,1) | 30,7 | 2.864 MB |
| 720p | 8 | 3840×2160 (x3) | **17,2 dk** (16,0-18,5) | 33,1 | 2.826 MB |
| 480p | 1 | 3408×1920 (x4) | **14,2 dk** | 40,4 | 2.367 MB |

Bölüm başına ortalama 17,5 dakika. Süreler saat farkıyla ölçüldü, programın açılışı dahil; arada aynı bilgisayara dosya da kopyalanıyordu. 1080p bölümler yukarıdaki 16,6 dakikalık tam bölümden yavaş çıktı; sebebini ayrıca ölçmedik. Çıktılarda kaynağın bütün kareleri var.

### Neden bu kadar hızlı?

DirectML ayrı bir büyütme programı değil, Windows'ta yapay zekâ modellerini ekran kartında çalıştıran Microsoft kütüphanesi. Model aynı kalıyor, onu çalıştıran motor değişiyor.

| Adım | Yalnız model, kare/sn |
|---|---|
| Video2X (ncnn/Vulkan, kare 200 piksellik parçalara bölünür) | 7,0-7,2 |
| DirectML, kare bölünmeden, tam hassasiyet (FP32) | 8,2 |
| + yarım hassasiyet (FP16) | 19,1 |
| + renk dönüşümü de ekran kartında (YUV giriş/çıkış) | **24,5** |

Üstüne **tekrar atlama** gelir: animede aynı çizim birkaç kare ekranda kalır. Öncekiyle aynı olan kare yeniden büyütülmez, büyütülmüş hali kopyalanır; kare sayısı ve süre değişmez. Tam bölümde karelerin %47'si büyütüldü. Kazanç sahneye göre değişir. Artık en yavaş halka ekran kartı değil, işlemcideki x264 kaydı.

### Kalite düşüyor mu?

- 5 dakikanın bütün kareleri Video2X çıktısıyla karşılaştırıldı: 255 üzerinden en büyük yerel fark 4,9; kayan ya da siyah kare yok. Gözle ayırt edemedik.
- Tekrar atlama açık ve kapalı çıktılar arasındaki en büyük yerel fark 1,6.
- **Renk** kaynaktakiyle aynı kalır (fark %2'nin altında). İstersen **canlı renk** seçeneği doygunluğu %20 (ya da senin yazdığın oranda) artırır; karar vermeden önce 15 saniyelik yan yana örnek izleyebilirsin.
- **Parlaklık:** Model açık tonları 3-4 seviye parlatıyordu; araç bunu düzeltip kaynağa eşitliyor.

### Sınırlar

Yalnız Windows ve yalnız RX 9070 XT ile denendi. DirectML'in NVIDIA ve Intel kartlarda da çalışması beklenir, denenmedi. HDR ve değişken kare hızlı videolar desteklenmez; sabit kare hızlı videoda birkaç kare eksikse boşluk önceki kareyle doldurulur.

## Öncesi ve sonrası (DirectML aracı)

Bu bölümdeki bütün 4K kareler yukarıdaki DirectML aracıyla üretildi.

![Yüz detayı](kareler/karsilastirma/detay-yuz.jpg)
![Yazı detayı](kareler/karsilastirma/detay-yazi.jpg)

Dört sürüm yan yana: kaynak, DirectML, DirectML canlı renk (%20) ve Anizium 4K:

![Önlük](kareler/karsilastirma/onluk.jpg)
![Market](kareler/karsilastirma/market.jpg)
![Teras](kareler/karsilastirma/teras.jpg)
![Kapı](kareler/karsilastirma/kapi.jpg)

Tam boy kareler: [önce (1080p)](kareler/once) · [sonra (4K)](kareler/sonra).

## Eski betikte (Real-ESRGAN programı) bulunan hatalar

Bu bölüm DirectML aracıyla ilgili değildir; ilk denemelerde kullanılan `video_buyut.bat` içindir. Sayfada "eski betik" denen yol budur: Real-ESRGAN'ın kendi programını (`realesrgan-ncnn-vulkan`) çalıştırır ve kareleri PNG olarak diske yazar.

| Belirti | Neden | Çözüm |
|---|---|---|
| Kırmızılar turuncuya kayıyor | PNG → video dönüşümü BT.601 ile ve etiketsiz yapılıyordu | Çıktı BT.709 yazılıp etiketleniyor |
| ~40 sn'de bir aynı kare iki kez | 20 sn'lik parça 479,52 kare ediyor, sınırdaki kare iki parçaya da giriyor (34.391 / 34.357 kare) | Parçalar kare numarasına göre bölünüyor |
| İlk denemede video 17:01'de bitti | 53. parça bozuktu (`moov atom not found`), betik fark etmeden `[TAMAM]` yazdı | Her parça ve son dosya kare sayısıyla doğrulanıyor |
| 17:01'de 23 kare eksik | İş, tekrarlı kareler de sayılarak ileriden sürdürüldü | Tekrarlı kare kalmadı; yarıda kalan iş baştan yapılmalı |

Düzeltilmiş betik 1000 karelik klipte denendi: 1000/1000 kare, sıra doğru, renk kaynakla uyumlu. Aşağıda "Yeni betik", bu eski yolun düzeltilmiş halidir:

![Eski betiğin renk hatası ve düzeltilmiş hali](kareler/karsilastirma/eski-yeni-betik.jpg)

**Anizium 4K:** Renkleri 1080p kaynağa göre %15-18 daha doygun, ton kayması yok (8 kare ölçümü). Hizalı 12 karelik ikinci ölçümde fark tam 1,20 kat çıktı ve bütün renklerde aynı. Kaynak bir fansub sürümü olduğu için resmi yayınla karşılaştırılmadan kesin sayılmaz.

## Eski betiğin (Real-ESRGAN programı) süresi

24 dakikalık bölüm (34.357 kare), eski betikle ölçülen: 20 sn'lik parça başına ~152 sn, **toplam ~3 saat**.

| Aşama (20 sn'lik parça) | Süre | Pay |
|---|---|---|
| Kare çıkarma | ~11 sn | %7 |
| Model + 4K PNG yazma | ~120 sn | %78 |
| 4K x264 encode | ~22 sn | %14 |

Model aşaması ölçümü (48 kare, 1080p → 4K; ilk iki satır 6 turun ortalaması, tur farkı en fazla 0,005; diğerleri tek tur). [betikler/hiz_olcumu.ps1](betikler/hiz_olcumu.ps1) yalnız ilk iki satırı ölçer; diğer ayarlar için betikteki listeyi değiştir:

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

## Linux daha hızlı mı?

**Hayır.** Aynı bilgisayarda (çift açılış) Ubuntu 26.04, Mesa 26.0.8 RADV ile ölçüldü: aynı Video2X sürümü, model, klip ve ayarlar.

| Sistem | kare/sn | 24 dk'lık bölüm (hesap) |
|---|---|---|
| Windows 11 (2 tur) | 6,8 ve 7,0 | ~1 saat 25 dk |
| Ubuntu, performans modu (5 tur) | 5,6 – 6,1 (ort. 6,0) | ~1 saat 35 dk |
| Ubuntu, dengeli mod (2 tur) | 5,3 ve 4,9 | ~1 saat 50 dk |
| Windows, iki kopya birlikte | toplam 8,4 | ~1 saat 10 dk |
| Ubuntu, iki kopya birlikte (tek tur, güç modu ölçüm sırasında değişmiş olabilir) | toplam 8,0 | ~1 saat 10 dk |

- Süreyi kısaltan Linux değil, program değişikliği.
- Ubuntu'da güç modu önemli: performans modu dengeliye göre yaklaşık %17 hızlı.
- Görüntü iki sistemde çok yakın: SSIM 0,991, PSNR 44 dB.
- Linux dosyası: `Video2X-x86_64.AppImage`, SHA-256 `8238fc38325107f0a08a140d069baee3db80c5ac7470b0a516cc683183f5f92d`. Kurmadan açılıp çalıştırıldı; model dosyası kaynak depodakiyle aynı.

## Video2X denemesi (Windows, RX 9070 XT)

Video2X 6.4.0, aynı model ve ölçek. Kareleri diske PNG yazmadan bellekte işliyor. 1080p kaynaktan 10 saniyelik klip:

| Deneme | kare/sn | 24 dk'lık bölüm (hesap) |
|---|---|---|
| Eski betik, Real-ESRGAN programı (tam bölümde ölçüldü) | ~3,2 | ~3 saat |
| **Video2X, x2 (1080p → 4K)**, x264 medium CRF 16 (2 tur) | 6,8 ve 7,0 | ~1 saat 25 dk |
| Video2X, x2 (1080p → 4K), yalnız model (2 tur) | 7,2 ve 7,0 | |
| Video2X, x2 (1080p → 4K), aynı anda iki kopya | toplam 8,4 | ~1 saat 10 dk |
| Video2X, x2 (720p → 1440p), yalnız model | 15,9 | |
| Video2X, x2 (480p → 960p), yalnız model | 34,0 | |

- [Bir kullanıcının aynı kartla bildirdiği ~17 kare/sn](https://github.com/k4yt3x/video2x/issues/1508) 1080p kaynakta x2 ile çıkmadı, video kaydı kapalıyken bile (7,0-7,2); 720p kaynaktaki hıza yakın. Bildirimde çözünürlük yazmıyor.
- Aynı klip düzeltilmiş betikle 68 sn, Video2X ile 35 sn sürdü; görüntü gözle ayırt edilemiyor (SSIM 0,995, PSNR 46,8 dB).
- Klipte kare sırası kaynakla aynı, renk doğru (BT.709), ses kopyalandı. Üç tam bölüm Video2X ile işlendi: [Naruto](#düşük-çözünürlüklü-kaynak-naruto-704464-25-karesn) (464p), [Bleach ve Kono Oto Tomare!](#çok-sıkıştırılmış-kaynaklar-bleach-ve-kono-oto-tomare) (396p ve 720p). 1080p tam bölüm Video2X ile denenmedi, süresi hesaptır.
- Bilinen kusur: Video2X 6.4.0 videonun en sonundaki birkaç kareyi yazmıyor (kısa kliplerin üçünde ve Bleach ile Kono tam bölümlerinde 2 kare, 0,08 sn; 528 karelik klipte ve Naruto tam bölümünde hiç); çözücüde kalan kareler boşaltılmıyor. Ortada kayıp görülmedi.
- Güvenlik: kaynak kodda ağ, süreç başlatma ya da dosya silme çağrısı bulunmadı; Defender temiz. Windows dosyası imzasız ve geliştirici özet yayımlamıyor. Denenen ZIP'in SHA-256'sı: `0337B6DCAE2BAD2FD13E43FBDB73EF728D2F6289F37CC3617E87AC3A1A5CF793`

```
video2x.exe -i bolum.mp4 -o bolum_4k.mp4 -p realesrgan -s 2 --realesrgan-model realesr-animevideov3 -c libx264 -e crf=16 -e preset=medium
```

**8K denemesi:** 1080p bölümün 1 dakikası (1439 kare) 1,2 dakikada 7680×4320 oldu; tekrar atlama açıktı, karelerin %41'i büyütüldü. 16 GB ekran belleği yetti. Yayındaki araç çıktıyı 4K ile sınırlar; bu deneme sınırı kaldırılmış geçici bir kopyayla ve x264 yerine ekran kartının HEVC kodlayıcısıyla (`hevc_amf`, QP 18/20) yapıldı, bu yüzden hızı ve boyutu (94 MB) diğer satırlarla doğrudan karşılaştırılamaz. Tam bölüm denenmedi.

## Dosya boyutu

Tam bölümler, ses dahil. Çıktılar x264 medium CRF 16 (Anizium hariç). MB = 1.000.000 bayt.

| Bölüm | Süre | Kaynak | Çıktı | Artış | Çıktı, dakika başına |
|---|---|---|---|---|---|
| Super no Ura de Yani Suu Futari 1 | 23 dk 53 sn | 1080p H.264, 347 MB | x2, 3840×2160, 2.063 MB | ~6 kat | 86 MB |
| **Aynı bölüm, DirectML aracı** | 23 dk 53 sn | 1080p H.264, 347 MB | x2, 3840×2160, **1.916 MB** | ~5,5 kat | **80 MB** |
| Naruto: Sunny Side Battle | 11 dk 27 sn | 704×464 H.264, 80 MB | x4, 2816×1856, 799 MB | ~10 kat | 70 MB |
| Bleach 208 | 24 dk 22 sn | 704×396 HEVC, 54 MB | x4, 2816×1584, 1.587 MB | ~30 kat | 65 MB |
| Kono Oto Tomare! 1 | 23 dk 55 sn | 1280×720 HEVC, 77 MB | x3, 3840×2160, 2.259 MB | ~29 kat | 94 MB |
| Bleach 48, DirectML aracı | 23 dk 13 sn | 640×480 HEVC, 55 MB | x4, 2560×1920, 1.741 MB | ~32 kat | 75 MB |
| Bleach 202, DirectML aracı | 24 dk 15 sn | 1280×720 H.264, 200 MB | x3, 3840×2160, 2.840 MB | ~14 kat | 117 MB |
| Karşılaştırma: Anizium 4K (Super no Ura 1) | 23 dk 40 sn | | 3840×2160 H.264, 1.755 MB | | 74 MB |

İlk satır eski betikle üretildi (23 kare eksik, bazı kareler tekrarlı; boyuta etkisi küçüktür). Naruto, Bleach 208 ve Kono çıktıları Video2X ile yapıldı.

**DirectML dosyayı büyütmüyor, biraz küçültüyor.** Aynı 5 dakika (7193 kare), aynı kayıt ayarı, yalnız görüntü:

| Yöntem | Boyut | Dakika başına | Video2X'e göre |
|---|---|---|---|
| Video2X | 420 MB | 84 MB | |
| Tekrar atlama + 2 Video2X | 431 MB | 86 MB | +%3 |
| DirectML aracı, tekrar atlama kapalı | 389 MB | 78 MB | -%7 |
| **DirectML aracı, tekrar atlama açık** | **385 MB** | **77 MB** | **-%8** |

Canlı renk seçeneği dosyayı ~%4 büyütüyor (3 dakikalık klipte 222 MB yerine 231 MB).

Ölçeğin boyuta etkisi (sessiz kısa kliplerden, dakika başına). Satırlar kendi içinde karşılaştırılmalı, Naruto klipleri CRF 14 ile yazıldı:

| Bölüm | x2 | x3 | x4 | x4 ağır model |
|---|---|---|---|---|
| Naruto (CRF 14) | 24 MB | 52 MB | 92 MB | 71 MB |
| Bleach (CRF 16) | 19 MB | | 64 MB | |
| Kono Oto Tomare! (CRF 16) | 29 MB | 62 MB | | |

- x2 yerine x4 seçmek dosyayı bu kliplerde 3-4 kat büyütüyor.
- Boyut sahneye göre değişir: hareketli ve ayrıntılı bölümler daha çok yer kaplar.

## Düşük çözünürlüklü kaynak: Naruto (704×464, 25 kare/sn)

**Sonuç (x4):** tam boy görmek için resme tıkla.

[![Naruto, x4 büyütülmüş kare](kareler/sonra/naruto-x4.jpg)](kareler/sonra/naruto-x4.jpg)

Aynı karenin [büyütülmeden önceki hali](kareler/once/naruto-464p.jpg).

Windows, RX 9070 XT, Video2X, x264 medium CRF 14. Üç sahneden kesilmiş 303 karelik klip, birer tur. Bölüm 11 dk 27 sn (17.169 kare).

| Ölçek ve model | Çıktı | İşlem hızı (kare/sn) | Tam bölüm (hesap) |
|---|---|---|---|
| x2 `realesr-animevideov3` | 1408×928 | 37,9 | ~8 dk |
| x3 `realesr-animevideov3` | 2112×1392 | 30,3 | ~9 dk |
| **x4 `realesr-animevideov3` (seçilen)** | 2816×1856 | 21,6 | ~13 dk |
| x4 `realesrgan-plus-anime` | 2816×1856 | 4,5 | ~1 saat 3 dk |

![Yüz: kaynak, x2, x3, x4, ağır model](kareler/karsilastirma/naruto-yuz.jpg)
![Çöl: kaynak, x2, x3, x4, ağır model](kareler/karsilastirma/naruto-col.jpg)

- x2, x3 ve x4 birbirine çok yakın; asıl fark kaynak ile x2 arasında.
- Ağır model daha keskin ama gözleri ve ince çizgileri bozuyor.
- **Tam bölüm x4 (ölçüldü):** 11,6 dakika, ortalama 24,8 kare/sn (CRF 16), 799 MB. 17.169 karenin tamamı var, kare zamanları kaynakla aynı, ses birebir aynı.
- **En-boy oranı:** Kaynak 704×464 kare pikselli. Bölümün 16:9 olduğu tahmin edilip çıktıya oran bilgisi sonradan, yeniden kodlamadan eklendi; oynatıcıda 3300×1856 gibi görünür. Yukarıdaki büyük kare de böyle.

## Çok sıkıştırılmış kaynaklar: Bleach ve Kono Oto Tomare!

Windows, RX 9070 XT, Video2X, `realesr-animevideov3`, x264 medium CRF 16. İki sahneden kesilmiş 192 karelik klipler, birer tur. Kaynak bölümler ~24 dakika için yalnız 54 ve 77 MB (HEVC).

| Bölüm | Kaynak | Ölçek | Çıktı | İşlem hızı (kare/sn) |
|---|---|---|---|---|
| Bleach 208 | 704×396 | x2 | 1408×792 | 48,0 |
| **Bleach 208** | 704×396 | **x4 (seçilen)** | 2816×1584 | 27,4 |
| Kono Oto Tomare! 1 | 1280×720 | x2 | 2560×1440 | 14,8 |
| **Kono Oto Tomare! 1** | 1280×720 | **x3 (seçilen)** | 3840×2160 | 12,0 |

Bleach, x4 ([önceki hali](kareler/once/bleach-396p.jpg)):

[![Bleach, x4 büyütülmüş kare](kareler/sonra/bleach-x4.jpg)](kareler/sonra/bleach-x4.jpg)

Kono Oto Tomare!, x3, 4K ([önceki hali](kareler/once/kono-720p.jpg)):

[![Kono Oto Tomare!, 4K kare](kareler/sonra/kono-x3-4k.jpg)](kareler/sonra/kono-x3-4k.jpg)

Yakın kesitler (soldan sağa: kaynak, x2, seçilen ölçek):

![Bleach yakın kesit](kareler/karsilastirma/bleach.jpg)
![Kono Oto Tomare! yakın kesit](kareler/karsilastirma/kono.jpg)

- Tırtıklar ve sıkıştırma izleri belirgin biçimde azaldı, bu sahnelerde gözler ve çizgiler bozulmadı.
- Görüntüye gömülü yazı ve logolar da netleşiyor, silinmiyor.
- **Bleach tam bölüm x4 (ölçüldü):** 24,8 dakika, ortalama 23,6 kare/sn; aynı anda Kono da işleniyordu. Sondaki 2 kare dışında kareler tam, zamanlar ve ses kaynakla aynı.
- **Kono Oto Tomare! tam bölüm x3, 4K (ölçüldü):** 54,8 dakika, ortalama 10,5 kare/sn; ilk 25 dakikada Bleach de işleniyordu, sonrasında kısa denemeler de yapıldı. Sondaki 2 kare dışında kareler tam, zamanlar ve ses kaynakla aynı.

- **Renk etiketi:** Bu bölümlerin kaynağında renk etiketi yoktu, Video2X de eklemiyor. Etiketsiz videoda oynatıcı renk standardını tahmin eder ve büyütülmüş eski bir videoda yanılabilir. Buradaki çıktılara etiket sonradan, yeniden kodlamadan eklendi (Bleach BT.601, Kono BT.709); hazır betik artık bunu kendisi yapıyor.

## Google Colab denemesi

> **Google AI Pro öğrenci aboneliğiyle** test edildi. Aylık hak: **800 işlem birimi**. Kart boşta dursa da açık kaldığı sürece birim harcar; A100 her zaman bulunmuyor.

Aynı klip, aynı model ağırlıkları; NVIDIA kartta PyTorch (`torch.compile`, fp16) ile. Betik: [betikler/colab_olcum.py](betikler/colab_olcum.py). Hızlar video okuma ve kaydetme dahil.

| Kart | kare/sn | 24 dk'lık bölüm (hesap) | Harcama |
|---|---|---|---|
| **A100 40 GB (x264 veryfast CRF 16)** | **39,3** | **~15 dk** | saatte 9,59 birim, bölüm başına ~2,3 |
| A100 40 GB (x264 medium CRF 16) | 16,8 | ~34 dk | bölüm başına ~5,5 |
| L4 (NVENC H.264) | 9,1 | ~1 saat 5 dk | saatte 2,73 birim, bölüm başına ~3 |
| L4 (x264 medium CRF 16) | 8,3 | ~1 saat 10 dk | |
| T4 (NVENC H.264) | 2,9 | ~3 saat 20 dk | saatte 1,32 birim |
| G4 | ölçülemedi | | boş kart bulmak çok zor: 23 Aralık 2026'dan beri neredeyse her gün denendi, hiç çıkmadı (son deneme 29 Aralık 2026) |

- Görüntü Video2X ile aynı düzeyde: SSIM 0,994 (A100 veryfast 0,994, medium 0,994).
- A100'de model tek başına 43,5 kare/sn. NVENC olmadığı için kayıt işlemcide (12 vCPU) yapılıyor; `medium` ayarında darboğaz kart değil, işlemci. Betik: [betikler/colab_olcum_a100.py](betikler/colab_olcum_a100.py).
- RX 9070 XT ile farkın bir kısmı programdan geliyor (Video2X/Vulkan'a karşı PyTorch/CUDA), kartların doğrudan yarışı değil.
- L4'te aynı anda 1 yerine 8 kare işlemek hızlandırmadı (6,7 → 6,4 kare/sn): sınır bellek değil, hesap gücü.
- Yükleme ve indirme süreye dahil değil (bölüm ~350 MB, 4K çıktı ~2 GB).

### Bütün modeller (A100)

[![Bleach karesinde bütün modeller ve tahmini süreleri](kareler/karsilastirma/modeller-bleach.jpg)](kareler/karsilastirma/modeller-bleach.jpg)

Kareler Bleach 208'den (704×396). Süreler bu bölümün değil, 24 dakikalık **1080p** bir bölümün 4K'ya büyütülmesi için hesaptır; büyük görmek için resme tıkla.

Video2X ile gelen büyütme modelleri, 1080p → 4K, PyTorch. x4 modellerin çıktısı 4K'ya küçültüldü. "Kayıt dahil" sütunu x264 veryfast CRF 16 ile; süreler 24 dakikalık bölüm için hesap.

| Model | Yalnız model (kare/sn) | Kayıt dahil (kare/sn) | Bölüm (hesap) |
|---|---|---|---|
| **Real-ESRGAN `realesr-animevideov3` x2** | 43,5 | **39,3** | **~15 dk** |
| Real-ESRGAN `realesr-animevideov3` x4 | 45,8 | 36,7 | ~16 dk |
| Real-CUGAN nose x2 | 27,5 | 25,6 | ~22 dk |
| Real-CUGAN se x2 | 26,8 | 25,0 | ~23 dk |
| Real-CUGAN pro x2 | 26,8 | 24,9 | ~23 dk |
| Real-CUGAN se x2, güçlü temizleme (denoise3x) | 26,7 | | ~21 dk (yalnız model) |
| Real-CUGAN se x4 | 20,4 | 19,6 | ~29 dk |
| Real-ESRGAN `realesr-generalv3` x4 | 24,2 | 23,0 | ~25 dk |
| Real-ESRGAN `realesr-generalv3-wdn` x4 | 24,1 | | ~24 dk (yalnız model) |
| Real-ESRGAN `realesrgan-plus-anime` x4 | 4,3 | | ~2 saat 15 dk (yalnız model) |
| Real-ESRGAN `realesrgan-plus` x4 | 0,84 | | ~11 saat 20 dk (yalnız model) |

![Naruto, bütün modeller](kareler/karsilastirma/modeller-naruto.jpg)
![Super no Ura, bütün modeller](kareler/karsilastirma/modeller-super.jpg)

- Temiz 1080p kaynakta modeller arasındaki fark çok küçük; en hızlısını seçmek yeterli.
- Çok sıkıştırılmış kaynakta `realesr-animevideov3` izleri en iyi temizleyenlerden; Real-CUGAN se/pro kaynağa daha yakın ve yumuşak, `plus` modelleri ince çizgilere kaynakta olmayan karalamalar ekleyebiliyor.
- PSNR/SSIM bilerek yazılmadı: bu testte düz bicubic en yüksek PSNR'ı aldı, yani ölçüm görünen kaliteyi yansıtmıyor.
- Betikler: [betikler/colab_tum_modeller.py](betikler/colab_tum_modeller.py), [betikler/colab_ncnn.py](betikler/colab_ncnn.py).

### Colab'da nasıl çalıştırılır?

1. [colab.research.google.com](https://colab.research.google.com) adresinde yeni not defteri aç, **Çalışma zamanı → Çalışma zamanı türünü değiştir** ile bir GPU seç.
2. Soldaki dosya panelinden 1080p, 10-20 saniyelik bir klibi `klip.mp4` adıyla `/content` içine yükle.
3. Bir hücrede çalıştır (A100 için `colab_olcum_a100.py`, L4 ve T4 için `colab_olcum.py`):

```
!git clone --depth 1 https://github.com/ssahisn7/anime-4k-upscale-realesrgan-video2x /content/depo
!wget -q -O /content/m.bin https://github.com/k4yt3x/video2x/raw/6.4.0/models/realesrgan/realesr-animevideov3-x2.bin
!python /content/depo/betikler/colab_olcum_a100.py
```

4. İş bitince **Çalışma zamanı → Bağlantıyı kes ve sil**; yoksa birim harcamaya devam eder.

Bunlar hız ölçüm betikleridir: çıktı sessizdir, 23,976 kare/sn varsayar ve ölçüm için klibi birkaç kez tekrarlar. Ölçümler burada Colab'ın komut satırı aracıyla yapıldı; yukarıdaki hücre biçimi ayrıca denenmedi.

## Klasik model mi, plus-anime mi?

![Kaynak, animevideov3 x4, Real-CUGAN se x2, plus-anime x4](kareler/karsilastirma/bleach-dort-model.jpg)

Soldan sağa: kaynak, `realesr-animevideov3` x4, Real-CUGAN se x2 (conservative), `realesrgan-plus-anime` x4.

> **Görüşümüz:** `plus-anime` x4 daha keskin ve daha güzel görünüyor, ama klasik `animevideov3` x4 ile arasında RX 9070 XT'de uğraşmaya değecek bir kalite farkı yok. Kullanmak istediğin fazladan Google Colab birimin varsa A100'de yapılabilir.

| 24 dk'lık bölüm, `plus-anime` x4 (hesap) | RX 9070 XT | A100 |
|---|---|---|
| 396p kaynak (Bleach gibi) | ~1 saat 50 dk | ~20 dk, ~3 birim |
| 1080p kaynak | ~13 saat | ~2 saat 15 dk, ~22 birim |

Süreler kısa kliplerin hızından, piksel sayısına göre hesaplandı; A100'de video kaydı dahil değil.

**Renkleri değiştiriyor mu?** Bleach 208'den iki 10 saniyelik klipte (RX 9070 XT, Video2X) ortalama doygunluk:

| Klip | Kaynak | animevideov3 x4 | Real-CUGAN se x2 | plus-anime x4 |
|---|---|---|---|---|
| Yoruichi | 30,6 | 31,3 | 31,1 | 30,6 |
| Veranda | 10,0 | 10,8 | 10,0 | 10,0 |

`plus-anime` daha canlı görünse de doygunluğu kaynakla aynı; fark keskin ve koyu çizgilerden geliyor. Hiçbiri Anizium'daki kadar büyük bir renk farkı üretmiyor.

## Adore denemesi (renarchi)

[renarchi'nin Adore modeli](https://github.com/renarchi/Re-SISR) DirectML ile aynı ekran kartında (RX 9070 XT) denendi. **Sonuç: `animevideov3` ile devam ediyoruz, Adore araca eklenmedi.** Adore 1080p'de biraz daha hızlı ama görüntü çoğu kaynakta daha az temiz. Yalnız 2 kat büyüttüğü için 480p ve 720p kaynakta 4K'ya da ulaşmıyor.

24 saniyelik klipler, tekrar atlama açık, x264 kaydı dahil:

| Kaynak | `animevideov3` | Adore | Kör izlemede tercih |
|---|---|---|---|
| 1080p, hareketli (*Kobayashi* S1) | 25,0 kare/sn → 2160p | 25,4 kare/sn → 2160p | `animevideov3`, küçük fark |
| 1080p, karanlık (*DanMachi III* OVA) | 23,1 kare/sn → 2160p | 25,5 kare/sn → 2160p | Adore, küçük fark |
| 720p (*Kobayashi* S1) | 35,5 kare/sn → 2160p | 70,5 kare/sn → 1440p | `animevideov3`, büyük fark |
| 568p (*Witch Craft Works* OVA) | 20,8 kare/sn → 2272p | 79,6 kare/sn → 1136p | `animevideov3`, büyük fark |
| 400p (*Hori-san to Miyamura-kun*) | 101,3 kare/sn → 1600p | 352,3 kare/sn → 800p | `animevideov3`, küçük fark |

1080p altındaki hızlar eşit karşılaştırma değil: Adore orada daha az piksel üretiyor. Ayrı bir 1 dakikalık 1080p klipte (*Kobayashi* S2) `animevideov3` 31,5, Adore 34,3 kare/sn verdi; atlama kapalıyken 24,4 ve 32,8. Tam bölümde ölçülmedi.

![Beş kaynakta kaynak, animevideov3 ve Adore](kareler/karsilastirma/adore-kaynaklar.jpg)

![1080p kaynak, animevideov3 ve Adore](kareler/karsilastirma/adore.jpg)

- **`animevideov3`:** çizgileri daha düzgün, sıkıştırma izlerini ve tırtıkları daha iyi temizliyor; çizgiyi kalınlaştırıyor, ince dokuyu biraz düzleştiriyor.
- **Adore:** çizgileri daha ince ve kaynağa yakın, karanlık sahnede ince parlak ayrıntıları daha iyi koruyor; düşük çözünürlükte izler ve tırtıklar kalıyor.
- **Kör izleme:** 10 saniyelik yan yana klipler, model adı verilmeden ve taraflar karışık olarak yapay zekâya (Gemini 4 Neon) izletildi. Her kaynaktan tek klip var, sonuç kesin bir sıralama değil.
- Aynı geliştiricinin önceki modeli Fallin (fp16) DirectML'de çalışmadı: hata vermedi ama görüntüyü iyileştirmeden büyüttü.

Bu seviyede bir modeli bir Türk geliştiricinin yapması başlı başına harika bir şey. renarchi'yi tebrik ediyor, başarılarının devamını bekliyoruz. 👏

## Bleach 208: kaynak, x4 ve Anizium 1440p

![Kaynak, x4, Anizium](kareler/karsilastirma/bleach-uclu.jpg)

Soldan sağa: 704×396 kaynak, bizim x4, Anizium 1440p. 14 sahnede ölçülen renk farkı: Anizium, SD → HD renk standardı dönüşümünü doğru yapmış, buna ek olarak renkler bu kaynağa göre **~%26 daha doygun**. Super no Ura'da da %15-18 fazlaydı. Kaynaklar farklı kopyalar olduğu için resmi yayınla karşılaştırılmadan filtre olduğu kesin sayılmaz.

Anizium sürümü daha düşük çözünürlüğe rağmen belirgin biçimde daha net. En olası neden başlangıç kaynağı: bizimki 704×396 ve bölümün tamamı 54 MB. Kaynakta olmayan detayı model geri getiremez; daha iyi bir kopya varsa önce onu kullan.

## Kullanım

### Gerekenler

- **Video2X 6.4.0:** [resmi sürüm sayfası](https://github.com/k4yt3x/video2x/releases/tag/6.4.0), `video2x-windows-amd64.zip`
- **FFmpeg:** [ffmpeg.org](https://ffmpeg.org/download.html), `ffmpeg.exe` ve `ffprobe.exe`
- **Real-ESRGAN (yalnız eski yol için):** [xinntao/Real-ESRGAN](https://github.com/xinntao/Real-ESRGAN)

### En hızlısı: DirectML

[betikler/directml](betikler/directml) klasörünün içeriğini bir yere koy, FFmpeg'i ekle:

```
directml_kur.bat
directml_kur.ps1
directml_buyut.bat
directml_buyut.py
modeller\
tools\ffmpeg\bin\ffmpeg.exe
tools\ffmpeg\bin\ffprobe.exe
```

1. Bir kez `directml_kur.bat` çalıştır. Python, ONNX Runtime DirectML ve NumPy'yi python.org ile PyPI'den indirir, SHA-256 özetlerini doğrular ve yalnız bu klasöre (`tools\python`) açar; sisteme bir şey kurmaz.
2. Videoyu (ya da birkaçını) `directml_buyut.bat` üzerine sürükle.

- **Ölçek sorulur:** Enter = otomatik (600 satıra kadar x4, 800'e kadar x3, üstü x2).
- **Tekrar eden kareler atlansın mı?** Enter ya da E = atla (daha hızlı), H = her kareyi büyüt.
- **Önce 15 saniyelik örnek ister misin?** E dersen videonun ortasından 15 saniyeyi seçtiğin ayarlarla büyütür (RX 9070 XT'de ~15 sn) ve oynatıcıda açar: solda kaynak rengi, sağda canlı renk. İzledikten sonra karar verirsin: `K` = kaynak rengi, `C` = canlı, `5-50` arası sayı = o oranla yeni örnek, `I` = iptal. Birden fazla videoda örnek ilkinden alınır, seçim hepsine uygulanır.
- **Örnek istemezsen, renkler %20 canlandırılsın mı?** Enter ya da H = kaynaktaki gibi kalır, E = daha canlı. Canlı çıktının adına `_canli` eklenir (başka oranda `_canli35` gibi).
- Sorusuz: `directml_buyut.bat -Olcek 0 -Atla e -Canli h bolum.mkv` (`-Canli` e, h ya da 0-50 arası bir yüzde alır)
- Ses kopyalanır. `.mkv` kaynakta altyazı ve ekler de kopyalanır; `.mp4`'e konamayan altyazı için uyarır.
- Çıktı `output\<ad>_directml_x2.mp4`; var olanın üzerine yazmaz. Kare sayısı ya da zamanı kaynakla tutmazsa `[TAMAM]` yazmaz ve yarım dosyayı siler.
- `modeller\` içindeki dosyalar Real-ESRGAN'ın resmî ağırlıklarından `model_yap.py` ile üretildi.

DirectML kullanmak istemeyenler için `betikler/video2x_hizli.ps1`, Video2X klasör düzeniyle çalışır: `powershell -ExecutionPolicy Bypass -File video2x_hizli.ps1 -Girdi bolum.mkv -Cikti bolum_4k.mkv`

### Video2X

Bir klasörü şöyle hazırla, sonra videoyu (ya da birkaçını) `video2x_buyut.bat` üzerine sürükle:

```
video2x_buyut.bat
video2x_buyut.ps1
tools\video2x\video2x.exe        (ZIP'in bütün içeriği bu klasöre)
tools\ffmpeg\bin\ffmpeg.exe
tools\ffmpeg\bin\ffprobe.exe
```

- **Ölçek sorulur:** Enter'a basarsan kaynağa göre seçer: 600 satıra kadar x4, 800'e kadar x3, üstü x2. İstersen 2, 3 ya da 4 yaz; çıktı 2400 satırı geçecekse küçültülür. Soru çıkmasın istersen: `video2x_buyut.bat -Olcek 4 bolum.mkv` (0 = otomatik).
- **Renk etiketi:** Kaynakta yoksa yeniden kodlamadan eklenir (576 satıra kadar BT.601, üstü BT.709 varsayılır).
- Birden fazla videoda aynı anda iki tanesi işlenir, biten yerine sıradaki geçer.
- Çıktı `output\<ad>_video2x_x2.mp4` (ya da x3, x4; kaynak `.mkv` ise `.mkv`); var olan çıktının üzerine yazmaz.
- Kareler kaynakla karşılaştırılır: sondaki en fazla 5 kare dışında eksik ya da zaman kayması varsa `[TAMAM]` yazmaz. Ses kaymasında uyarır.
- Kısa kliplerle denendi: 396p x2/x3/x4, 720p x3, 1080p x2.

Betiksiz, elle (`-s` değeri ölçektir: 2, 3 ya da 4):

```
video2x.exe -i bolum.mkv -o bolum_x4.mkv -p realesrgan -s 4 --realesrgan-model realesr-animevideov3 -c libx264 -e crf=16 -e preset=medium
```

### Eski yol

`betikler/video_buyut.bat` dosyasını Real-ESRGAN klasörüne koy (yanında `realesrgan-ncnn-vulkan.exe`, `models\`, `tools\ffmpeg\bin\`), videoyu üzerine sürükle: model `1`, ölçek `2`, süre `0`. Sonda iki kare sayısı aynı olmalı. `video_buyut.eski.bat` yalnız karşılaştırma için duruyor.

## Lisans

Betikler ve yazılar [MIT lisansı](LICENSE) ile paylaşılır: kullanabilir, değiştirebilir ve dağıtabilirsin. Anime kareleri bu lisansa dahil değildir. Video2X, Real-ESRGAN programı ve FFmpeg depoda yer almaz, kendi lisanslarına tabidir. `betikler/directml/modeller` içindeki modeller Real-ESRGAN ağırlıklarından dönüştürülmüştür ve [BSD-3-Clause lisansına](betikler/directml/modeller/LISANS-Real-ESRGAN.txt) tabidir.

Kareler "Super no Ura de Yani Suu Futari", "Naruto Shippuuden: Sunny Side Battle", "Bleach" ve "Kono Oto Tomare!" animelerinden, yalnız teknik karşılaştırma içindir; hakları sahiplerine aittir. Bu depoda video yoktur.
