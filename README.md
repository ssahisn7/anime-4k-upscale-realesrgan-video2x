# Anime'yi yapay zekâyla 4K'ya büyütme: Real-ESRGAN ve Video2X ile hız ve kalite testleri (RX 9070 XT, Windows, Linux, Google Colab)

**Türkçe** | [English](README.en.md)

396p, 464p, 720p ve 1080p anime bölümlerini ev bilgisayarında 4K'ya kadar büyütme denemelerinin kaydı. Gerçek ölçümler, öncesi/sonrası kareler, karşılaşılan hatalar ve hazır Windows betikleri burada.

**Ne bulabilirsin?**
- **Ne kadar sürer?** 24 dakikalık 1080p bölüm: eski betikle ~3 saat, Video2X ile ~1 saat 25 dakika (kısa klip hızından hesap).
- **Hangi ölçek?** Düşük çözünürlüklü kaynaklarda [x2, x3 ve x4 karşılaştırması](#düşük-çözünürlüklü-kaynak-naruto-704464-25-karesn).
- **Windows mu Linux mu?** [Aynı bilgisayarda ölçüm](#linux-daha-hızlı-mı): Windows ~%15 önde.
- **Bulut kartı değer mi?** [Google Colab A100, L4 ve T4 sonuçları](#google-colab-denemesi) ve [A100'de bütün modeller](#bütün-modeller-a100).
- **Hazır betik:** videoyu üzerine sürükle, [4K çıktısını al](#kullanım).

**Test sistemi:** Radeon RX 9070 XT 16 GB · Ryzen 5 7500F (6/12) · 32 GB RAM · Windows 11 ve Ubuntu 26.04 (çift açılış)
**Programlar:** Video2X 6.4.0 ve `realesrgan-ncnn-vulkan` 20220424 (Vulkan), FFmpeg ([indirme bağlantıları](#kullanım))
**Model:** `realesr-animevideov3`, çıktı x264 medium CRF 16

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
| Eski betik (tam bölümde ölçüldü) | ~3,2 | ~3 saat |
| **Video2X, x2 (1080p → 4K)**, x264 medium CRF 16 (2 tur) | 6,8 ve 7,0 | ~1 saat 25 dk |
| Video2X, x2 (1080p → 4K), yalnız model (2 tur) | 7,2 ve 7,0 | |
| Video2X, x2 (1080p → 4K), aynı anda iki kopya | toplam 8,4 | ~1 saat 10 dk |
| Video2X, x2 (720p → 1440p), yalnız model | 15,9 | |
| Video2X, x2 (480p → 960p), yalnız model | 34,0 | |

- [Bir kullanıcının aynı kartla bildirdiği ~17 kare/sn](https://github.com/k4yt3x/video2x/issues/1508) 1080p kaynakta x2 ile çıkmadı, video kaydı kapalıyken bile (7,0-7,2); 720p kaynaktaki hıza yakın. Bildirimde çözünürlük yazmıyor.
- Aynı klip düzeltilmiş betikle 68 sn, Video2X ile 35 sn sürdü; görüntü gözle ayırt edilemiyor (SSIM 0,995, PSNR 46,8 dB).
- Klipte kare sırası kaynakla aynı, renk doğru (BT.709), ses kopyalandı. Üç tam bölüm Video2X ile işlendi: [Naruto](#düşük-çözünürlüklü-kaynak-naruto-704464-25-karesn) (464p), [Bleach ve Kono Oto Tomare!](#çok-sıkıştırılmış-kaynaklar-bleach-ve-kono-oto-tomare) (396p ve 720p). **1080p tam bölüm denenmedi**, süresi hesaptır.
- Bilinen kusur: Video2X 6.4.0 videonun en sonundaki birkaç kareyi yazmıyor (kısa kliplerin üçünde ve Bleach ile Kono tam bölümlerinde 2 kare, 0,08 sn; 528 karelik klipte ve Naruto tam bölümünde hiç); çözücüde kalan kareler boşaltılmıyor. Ortada kayıp görülmedi.
- Güvenlik: kaynak kodda ağ, süreç başlatma ya da dosya silme çağrısı bulunmadı; Defender temiz. Windows dosyası imzasız ve geliştirici özet yayımlamıyor. Denenen ZIP'in SHA-256'sı: `0337B6DCAE2BAD2FD13E43FBDB73EF728D2F6289F37CC3617E87AC3A1A5CF793`

```
video2x.exe -i bolum.mp4 -o bolum_4k.mp4 -p realesrgan -s 2 --realesrgan-model realesr-animevideov3 -c libx264 -e crf=16 -e preset=medium
```

## OpScale denemesi (Windows, RX 9070 XT)

[OpScale](https://github.com/OpenScalerLabs/OpScale), yukarıdaki 17 kare/sn bildirimini yazan kişinin kendi programı: ONNX modelini DirectML ile çalıştırıyor. Aynı `realesr-animevideov3` x2 ağırlıkları, Video2X'in dosyasından ONNX'e çevrilerek kullanıldı. 1080p → 4K, birer tur:

| Deneme | kare/sn |
|---|---|
| OpScale, 512 piksellik parçalar (120 kare, baştan sona) | 0,8 |
| OpScale, 1120 piksellik parçalar (40 kare, yalnız büyütme aşaması) | 1,1 |
| Aynı model DirectML ile, OpScale olmadan (yalnız model) | 7,7 |
| Karşılaştırma: Video2X (yalnız model) | 7,0 ve 7,2 |

- Yavaşlık modelden ya da DirectML'den değil: OpScale kareleri tek tek işliyor ve her 4K kareyi diske PNG olarak yazıyor.
- Görüntü Video2X ile çok yakın (SSIM 0,997, küçültülmüş 60 karede). Çıktıda fazladan bir kare var (120 → 121) ve renk etiketi yok.
- Güvenlik: kodun tamamı okundu; ağ bağlantısı yok, yalnız FFmpeg çalıştırıyor. Depoda hazır program ve model yok.

## Dosya boyutu

Tam bölümler, ses dahil. Çıktılar x264 medium CRF 16 (Anizium hariç). MB = 1.000.000 bayt.

| Bölüm | Süre | Kaynak | Çıktı | Artış | Çıktı, dakika başına |
|---|---|---|---|---|---|
| Super no Ura de Yani Suu Futari 1 | 23 dk 53 sn | 1080p H.264, 347 MB | x2, 3840×2160, 2.063 MB | ~6 kat | 86 MB |
| Naruto: Sunny Side Battle | 11 dk 27 sn | 704×464 H.264, 80 MB | x4, 2816×1856, 799 MB | ~10 kat | 70 MB |
| Bleach 208 | 24 dk 22 sn | 704×396 HEVC, 54 MB | x4, 2816×1584, 1.587 MB | ~30 kat | 65 MB |
| Kono Oto Tomare! 1 | 23 dk 55 sn | 1280×720 HEVC, 77 MB | x3, 3840×2160, 2.259 MB | ~29 kat | 94 MB |
| Karşılaştırma: Anizium 4K (Super no Ura 1) | 23 dk 40 sn | | 3840×2160 H.264, 1.755 MB | | 74 MB |

Super no Ura çıktısı eski betikle üretildi (23 kare eksik, bazı kareler tekrarlı); boyuta etkisi küçüktür.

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
| G4 | ölçülemedi | | 23 Aralık 2026'da boş kart verilmedi |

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

## Bleach 208: kaynak, x4 ve Anizium 1440p

![Kaynak, x4, Anizium](kareler/karsilastirma/bleach-uclu.jpg)

Soldan sağa: 704×396 kaynak, bizim x4, Anizium 1440p. 14 sahnede ölçülen renk farkı: Anizium, SD → HD renk standardı dönüşümünü doğru yapmış, buna ek olarak renkler bu kaynağa göre **~%26 daha doygun**. Super no Ura'da da %15-18 fazlaydı. Kaynaklar farklı kopyalar olduğu için resmi yayınla karşılaştırılmadan filtre olduğu kesin sayılmaz.

Anizium sürümü daha düşük çözünürlüğe rağmen belirgin biçimde daha net. En olası neden başlangıç kaynağı: bizimki 704×396 ve bölümün tamamı 54 MB. Kaynakta olmayan detayı model geri getiremez; daha iyi bir kopya varsa önce onu kullan.

## Kullanım

### Gerekenler

- **Video2X 6.4.0:** [resmi sürüm sayfası](https://github.com/k4yt3x/video2x/releases/tag/6.4.0), `video2x-windows-amd64.zip`
- **FFmpeg:** [ffmpeg.org](https://ffmpeg.org/download.html), `ffmpeg.exe` ve `ffprobe.exe`
- **Real-ESRGAN (yalnız eski yol için):** [xinntao/Real-ESRGAN](https://github.com/xinntao/Real-ESRGAN)

### Önerilen: Video2X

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

Betikler ve yazılar [MIT lisansı](LICENSE) ile paylaşılır: kullanabilir, değiştirebilir ve dağıtabilirsin. Anime kareleri bu lisansa dahil değildir. Video2X, Real-ESRGAN ve FFmpeg depoda yer almaz, kendi lisanslarına tabidir.

Kareler "Super no Ura de Yani Suu Futari", "Naruto Shippuuden: Sunny Side Battle", "Bleach" ve "Kono Oto Tomare!" animelerinden, yalnız teknik karşılaştırma içindir; hakları sahiplerine aittir. Bu depoda video yoktur.
