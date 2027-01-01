# Upscaling anime to 4K with AI: a 24-minute episode in 16.6 minutes with DirectML (Real-ESRGAN, Video2X, RX 9070 XT)

[Türkçe](README.md) | **English**

A drag-and-drop Windows tool that turns a 1080p anime episode into 4K on a home PC **in less time than the episode lasts**: **5.3x faster** than Video2X with the same model, and the picture looks the same. It comes with all our tests on 396p, 464p, 720p and 1080p sources: real measurements, before/after frames and the bugs we ran into.

[![24-minute episode: Real-ESRGAN app ~3 hours, Video2X ~1 hour 25 minutes, 2x Video2X with repeat skipping ~35 minutes, DirectML without skipping ~24 minutes, DirectML with repeat skipping 16.6 minutes](kareler/sure-en.svg)](#directml-tool-a-24-minute-episode-in-166-minutes)

**What's here?**
- **The fastest way:** [the DirectML tool](#directml-tool-a-24-minute-episode-in-166-minutes), why it is fast and [how to set it up](#fastest-directml).
- **Which scale?** [x2, x3 and x4 compared](#low-resolution-source-naruto-704464-25-fps) on low-resolution sources.
- **Windows or Linux?** [Measured on the same PC](#is-linux-faster): Windows is ~15% ahead.
- **Is a cloud GPU worth it?** [Google Colab A100, L4 and T4 results](#google-colab-test) and [every model on the A100](#all-models-a100).
- **Other scripts:** [Video2X and the old method](#video2x).

**Test system:** Radeon RX 9070 XT 16 GB · Ryzen 5 7500F (6/12) · 32 GB RAM · Windows 11 and Ubuntu 26.04 (dual boot)
**Software:** Video2X 6.4.0 and `realesrgan-ncnn-vulkan` 20220424 (Vulkan), FFmpeg ([download links](#usage))
**Model:** `realesr-animevideov3`, output x264 medium CRF 16

> Labels inside the comparison images, and the scripts' on-screen messages, are in Turkish. Common words: *kaynak* = source, *eski betik* = old script, *yeni betik* = the old script after our fixes (not DirectML), *bizim* = ours.

## DirectML tool: a 24-minute episode in 16.6 minutes

On an RX 9070 XT, a 23 min 53 s 1080p episode became 4K in **16.6 minutes**: **34.5 fps**, 1.4x the video's own speed. All 34357 frames are there and the audio is identical to the source.

**Try it** ([detailed usage](#fastest-directml)):
1. Download the [betikler/directml](betikler/directml) folder and put FFmpeg in `tools\ffmpeg\bin`.
2. Run `directml_kur.bat` once.
3. Drag a video onto `directml_buyut.bat`.

### How fast is it?

Four methods on the same 5-minute section (7193 frames), with the same model (`realesr-animevideov3`) and encoding (x264 medium CRF 16), encoding included, 1080p → 4K:

| Method | Time | fps | Speed |
|---|---|---|---|
| Video2X | 17 min 40 s | 6.8 | 1x |
| Skipping repeats + 2 Video2X at once (`video2x_hizli.ps1`) | 7 min 24 s | 16.2 | 2.4x |
| DirectML tool, repeat skipping **off** (every frame upscaled) | 5 min 5 s | 23.7 | 3.5x |
| **DirectML tool, repeat skipping on** (`directml_buyut.bat`) | **3 min 20 s** | **36.0** | **5.3x** |

Other sources with the DirectML tool:

| Source | Output | fps | Length tested |
|---|---|---|---|
| 1080p, full episode | 3840×2160 (x2) | **34.5** | 24 min |
| 1080p, vivid colours on | 3840×2160 (x2) | 35.1 | 3 min |
| 720p, full episode (Bleach 202) | 3840×2160 (x3) | **26.6** | 24 min 15 s, done in **21.9 minutes** |
| 480p, full episode (Bleach 48) | 2560×1920 (x4) | **45.5** | 23 min 13 s, done in **12.2 minutes** |
| 1080p → **8K** (experiment, see below) | 7680×4320 (x4) | 19.8 | 1 min |
| 720p | 3840×2160 (x3) | 32.7 | 12 s |
| 396p | 2816×1584 (x4) | 57.6 | 12 s |

Speed depends on how many frames repeat: 75% of the frames were upscaled in Bleach 202 and 71% in Bleach 48; the rest were repeats and were skipped. The 480p source is 4:3, so its x4 output is 2560×1920 rather than full 4K. Start-up time lowers the speed on 12-second clips, and one scene may not represent a whole episode. If you want every frame upscaled, a 24-minute episode takes ~24 minutes (estimated from the 5-minute run), roughly the length of the video itself.

### A season in a row: 14 episodes in 4 h 5 min

Season 1 of *Miss Kobayashi's Dragon Maid*, 14 episodes of ~24 minutes each, upscaled one after another with the DirectML tool. The source files had mixed resolutions. Repeat skipping and 20% vivid colour were on, encoded with x264 medium CRF 16:

| Source | Episodes | Output | Time per episode | fps | Average size |
|---|---|---|---|---|---|
| 1080p | 5 | 3840×2160 (x2) | **18.6 min** (17.9-19.1) | 30.7 | 2,864 MB |
| 720p | 8 | 3840×2160 (x3) | **17.2 min** (16.0-18.5) | 33.1 | 2,826 MB |
| 480p | 1 | 3408×1920 (x4) | **14.2 min** | 40.4 | 2,367 MB |

The average was 17.5 minutes per episode. Times are wall-clock and include program start-up; files were also being copied to and from the same PC during the run. The 1080p episodes were slower than the 16.6-minute full episode above; we haven't measured why. Every source frame is present in the outputs.

### Why is it so fast?

DirectML is not a separate upscaler: it is Microsoft's library for running AI models on the GPU in Windows. The model stays the same, only the engine running it changes.

| Step | Model only, fps |
|---|---|
| Video2X (ncnn/Vulkan, each frame split into 200-pixel tiles) | 7.0-7.2 |
| DirectML, whole frames, full precision (FP32) | 8.2 |
| + half precision (FP16) | 19.1 |
| + colour conversion on the GPU too (YUV in/out) | **24.5** |

**Skipping repeats** comes on top: in anime the same drawing often stays on screen for several frames. A frame identical to the previous one isn't upscaled again; the upscaled copy is reused, so frame count and duration don't change. In the full episode 47% of the frames were upscaled. The gain depends on the scene. The slowest link is now x264 encoding on the CPU, not the GPU.

### Does quality drop?

- Every frame of the 5 minutes was compared with the Video2X output: the largest local difference is 4.9 out of 255, with no shifted or black frames. We couldn't tell them apart by eye.
- The largest local difference between outputs with skipping on and off is 1.6.
- **Colour** stays the same as the source (within 2%). The optional **vivid colour** setting raises saturation by 20% (or a percentage you type); you can watch a 15-second side-by-side sample before deciding.
- **Brightness:** the model made light tones 3-4 levels brighter; the tool corrects this to match the source.

### Limits

Tested only on Windows with an RX 9070 XT. DirectML should also work on NVIDIA and Intel cards, but we haven't tried. HDR and variable-frame-rate videos are not supported; if a constant-rate video is only missing a few frames, the previous frame fills each gap.

## Before and after (DirectML tool)

Every 4K frame in this section was made with the DirectML tool above.

![Face detail](kareler/karsilastirma/detay-yuz.jpg)
![Text detail](kareler/karsilastirma/detay-yazi.jpg)

Four versions side by side: source, DirectML, DirectML with vivid colours (20%) and Anizium 4K (Anizium is a Turkish anime streaming site):

![Apron](kareler/karsilastirma/onluk.jpg)
![Market](kareler/karsilastirma/market.jpg)
![Terrace](kareler/karsilastirma/teras.jpg)
![Door](kareler/karsilastirma/kapi.jpg)

Full-size frames: [before (1080p)](kareler/once) · [after (4K)](kareler/sonra).

## Bugs found in the old script (Real-ESRGAN app)

This section is not about the DirectML tool; it covers `video_buyut.bat`, the script used in our first tests. This is what "old script" means on this page: it runs Real-ESRGAN's own program (`realesrgan-ncnn-vulkan`) and writes frames to disk as PNG.

| Symptom | Cause | Fix |
|---|---|---|
| Reds shift towards orange | PNG → video conversion used BT.601 and left the output untagged | Output is written and tagged as BT.709 |
| The same frame appears twice every ~40 s | A 20 s chunk is 479.52 frames, so the boundary frame lands in both chunks (34,391 / 34,357 frames) | Chunks are split by frame number |
| On the first attempt the video ended at 17:01 | Chunk 53 was corrupt (`moov atom not found`), and the script printed `[TAMAM]` ("done") without noticing | Every chunk and the final file are verified by frame count |
| 23 frames missing at 17:01 | The job was resumed too far ahead because duplicate frames were counted | No duplicate frames remain; an interrupted job must be restarted from the beginning |

The corrected script was tested on a 1000-frame clip: 1000/1000 frames, correct order, colours match the source. Below, "Yeni betik" is the fixed version of this old method:

![Colour bug in the old script and the fixed version](kareler/karsilastirma/eski-yeni-betik.jpg)

**Anizium 4K:** Colours are 15-18% more saturated than the 1080p source, with no hue shift (measured on 8 frames). A second measurement on 12 aligned frames gave exactly 1.20x, the same for every colour. The source is a fansub release, so this can't be considered certain without comparing against the official broadcast.

## Processing time of the old script (Real-ESRGAN app)

A 24-minute episode (34,357 frames), measured with the old script: ~152 s per 20 s chunk, **~3 hours in total**.

| Stage (20 s chunk) | Time | Share |
|---|---|---|
| Frame extraction | ~11 s | 7% |
| Model + writing 4K PNGs | ~120 s | 78% |
| 4K x264 encode | ~22 s | 14% |

Model stage measurements (48 frames, 1080p → 4K; the first two rows are the average of 6 runs, with a maximum difference of 0.005 between runs; the others are single runs). [betikler/hiz_olcumu.ps1](betikler/hiz_olcumu.ps1) measures only the first two rows; edit the list in the script for the other settings:

| `-j` | `-t` | s/frame |
|---|---|---|
| `1:2:2` (default) | auto | 0.238 |
| `2:2:10` | auto | 0.203 |
| `4:4:12` | auto | 0.199 |
| `4:4:12`, JPG output | auto | 0.193 |
| `2:2:10` | 480 | 0.196 |
| `2:2:10` | 1100 | 0.218 |
| `2:2:10` | 2000 | 0.237 |

- `-j 2:2:10` shortens the model stage by about 15%: ~20 minutes per episode (estimated, not measured on a full episode). A short 24-frame test showed no difference. It has not been added to the script yet.
- Switching to JPG or using more threads makes almost no difference; the remaining limit is the GPU's compute.

## Is Linux faster?

**No.** Measured on the same PC (dual boot) with Ubuntu 26.04 and Mesa 26.0.8 RADV: same Video2X version, model, clip and settings.

| System | fps | 24 min episode (estimate) |
|---|---|---|
| Windows 11 (2 runs) | 6.8 and 7.0 | ~1 h 25 min |
| Ubuntu, performance mode (5 runs) | 5.6 – 6.1 (avg. 6.0) | ~1 h 35 min |
| Ubuntu, balanced mode (2 runs) | 5.3 and 4.9 | ~1 h 50 min |
| Windows, two instances at once | 8.4 total | ~1 h 10 min |
| Ubuntu, two instances at once (single run, power mode may have changed during the measurement) | 8.0 total | ~1 h 10 min |

- What cuts the time is the change of program, not Linux.
- Power mode matters on Ubuntu: performance mode is about 17% faster than balanced.
- The picture is very close on both systems: SSIM 0.991, PSNR 44 dB.
- Linux file: `Video2X-x86_64.AppImage`, SHA-256 `8238fc38325107f0a08a140d069baee3db80c5ac7470b0a516cc683183f5f92d`. It was extracted and run without installing; the model file is identical to the one in the source repository.

## Video2X test (Windows, RX 9070 XT)

Video2X 6.4.0, same model and scale. It processes frames in memory without writing PNGs to disk. 10-second clip from a 1080p source:

| Test | fps | 24 min episode (estimate) |
|---|---|---|
| Old script, Real-ESRGAN app (measured on a full episode) | ~3.2 | ~3 h |
| **Video2X, x2 (1080p → 4K)**, x264 medium CRF 16 (2 runs) | 6.8 and 7.0 | ~1 h 25 min |
| Video2X, x2 (1080p → 4K), model only (2 runs) | 7.2 and 7.0 | |
| Video2X, x2 (1080p → 4K), two instances at once | 8.4 total | ~1 h 10 min |
| Video2X, x2 (720p → 1440p), model only | 15.9 | |
| Video2X, x2 (480p → 960p), model only | 34.0 | |

- [The ~17 fps one user reported with the same card](https://github.com/k4yt3x/video2x/issues/1508) was not reached at x2 with a 1080p source, even with video encoding turned off (7.0-7.2); it is close to the speed with a 720p source. The report doesn't state the resolution.
- The same clip took 68 s with the corrected script and 35 s with Video2X; the pictures are indistinguishable by eye (SSIM 0.995, PSNR 46.8 dB).
- In the clip, frame order matches the source, colours are correct (BT.709) and audio was copied. Three full episodes were processed with Video2X: [Naruto](#low-resolution-source-naruto-704464-25-fps) (464p), [Bleach and Kono Oto Tomare!](#heavily-compressed-sources-bleach-and-kono-oto-tomare) (396p and 720p). A full 1080p episode has not been tested with Video2X; its time is an estimate.
- Known flaw: Video2X 6.4.0 doesn't write the last few frames of a video (2 frames, 0.08 s, in all three short clips and in the full Bleach and Kono episodes; none in the 528-frame clip and the full Naruto episode); frames left in the decoder are not flushed. No loss was seen mid-video.
- Security: no network, process-launching or file-deletion calls were found in the source code; Defender reports it clean. The Windows file is unsigned and the developer doesn't publish a checksum. SHA-256 of the ZIP we tested: `0337B6DCAE2BAD2FD13E43FBDB73EF728D2F6289F37CC3617E87AC3A1A5CF793`

```
video2x.exe -i episode.mp4 -o episode_4k.mp4 -p realesrgan -s 2 --realesrgan-model realesr-animevideov3 -c libx264 -e crf=16 -e preset=medium
```

**8K experiment:** one minute of a 1080p episode (1439 frames) became 7680×4320 in 1.2 minutes, with repeat skipping on; 41% of the frames were upscaled. 16 GB of video memory was enough. The published tool limits output to 4K; this run used a temporary copy with the limit removed and the graphics card's HEVC encoder (`hevc_amf`, QP 18/20) instead of x264, so its speed and size (94 MB) can't be compared directly with the other rows. A full episode was not tested.

## File size

Full episodes, audio included. Outputs are x264 medium CRF 16 (except Anizium). MB = 1,000,000 bytes.

| Episode | Duration | Source | Output | Increase | Output per minute |
|---|---|---|---|---|---|
| Super no Ura de Yani Suu Futari 1 | 23 min 53 s | 1080p H.264, 347 MB | x2, 3840×2160, 2,063 MB | ~6x | 86 MB |
| **Same episode, DirectML tool** | 23 min 53 s | 1080p H.264, 347 MB | x2, 3840×2160, **1,916 MB** | ~5.5x | **80 MB** |
| Naruto: Sunny Side Battle | 11 min 27 s | 704×464 H.264, 80 MB | x4, 2816×1856, 799 MB | ~10x | 70 MB |
| Bleach 208 | 24 min 22 s | 704×396 HEVC, 54 MB | x4, 2816×1584, 1,587 MB | ~30x | 65 MB |
| Kono Oto Tomare! 1 | 23 min 55 s | 1280×720 HEVC, 77 MB | x3, 3840×2160, 2,259 MB | ~29x | 94 MB |
| Bleach 48, DirectML tool | 23 min 13 s | 640×480 HEVC, 55 MB | x4, 2560×1920, 1,741 MB | ~32x | 75 MB |
| Bleach 202, DirectML tool | 24 min 15 s | 1280×720 H.264, 200 MB | x3, 3840×2160, 2,840 MB | ~14x | 117 MB |
| For comparison: Anizium 4K (Super no Ura 1) | 23 min 40 s | | 3840×2160 H.264, 1,755 MB | | 74 MB |

The first row was made with the old script (23 frames missing, some duplicated; the effect on size is small). The Naruto, Bleach 208 and Kono outputs were made with Video2X.

**DirectML doesn't make files larger; they come out slightly smaller.** Same 5 minutes (7193 frames), same encoding settings, video only:

| Method | Size | Per minute | Compared with Video2X |
|---|---|---|---|
| Video2X | 420 MB | 84 MB | |
| Skipping repeats + 2 Video2X | 431 MB | 86 MB | +3% |
| DirectML tool, repeat skipping off | 389 MB | 78 MB | -7% |
| **DirectML tool, repeat skipping on** | **385 MB** | **77 MB** | **-8%** |

The vivid colour option makes the file ~4% larger (231 MB instead of 222 MB on a 3-minute clip).

Effect of scale on size (from short silent clips, per minute). Compare only within a row; the Naruto clips were encoded at CRF 14:

| Episode | x2 | x3 | x4 | x4 heavy model |
|---|---|---|---|---|
| Naruto (CRF 14) | 24 MB | 52 MB | 92 MB | 71 MB |
| Bleach (CRF 16) | 19 MB | | 64 MB | |
| Kono Oto Tomare! (CRF 16) | 29 MB | 62 MB | | |

- Choosing x4 instead of x2 makes the file 3-4 times larger in these clips.
- Size depends on the scene: episodes with more motion and detail take more space.

## Low-resolution source: Naruto (704×464, 25 fps)

**Result (x4):** click the image to see it at full size.

[![Naruto, frame upscaled x4](kareler/sonra/naruto-x4.jpg)](kareler/sonra/naruto-x4.jpg)

The same frame [before upscaling](kareler/once/naruto-464p.jpg).

Windows, RX 9070 XT, Video2X, x264 medium CRF 14. A 303-frame clip cut from three scenes, one run each. The episode is 11 min 27 s (17,169 frames).

| Scale and model | Output | Processing speed (fps) | Full episode (estimate) |
|---|---|---|---|
| x2 `realesr-animevideov3` | 1408×928 | 37.9 | ~8 min |
| x3 `realesr-animevideov3` | 2112×1392 | 30.3 | ~9 min |
| **x4 `realesr-animevideov3` (chosen)** | 2816×1856 | 21.6 | ~13 min |
| x4 `realesrgan-plus-anime` | 2816×1856 | 4.5 | ~1 h 3 min |

![Face: source, x2, x3, x4, heavy model](kareler/karsilastirma/naruto-yuz.jpg)
![Desert: source, x2, x3, x4, heavy model](kareler/karsilastirma/naruto-col.jpg)

- x2, x3 and x4 are very close to each other; the real difference is between the source and x2.
- The heavy model is sharper but damages eyes and thin lines.
- **Full episode at x4 (measured):** 11.6 minutes, 24.8 fps on average (CRF 16), 799 MB. All 17,169 frames are present, frame timing matches the source and the audio is identical.
- **Aspect ratio:** The source is 704×464 with square pixels. We guessed that the episode is meant to be 16:9 and added the ratio to the output afterwards, without re-encoding; players show it at about 3300×1856. The large frame above is shown the same way.

## Heavily compressed sources: Bleach and Kono Oto Tomare!

Windows, RX 9070 XT, Video2X, `realesr-animevideov3`, x264 medium CRF 16. 192-frame clips cut from two scenes, one run each. The source episodes are only 54 and 77 MB for ~24 minutes (HEVC).

| Episode | Source | Scale | Output | Processing speed (fps) |
|---|---|---|---|---|
| Bleach 208 | 704×396 | x2 | 1408×792 | 48.0 |
| **Bleach 208** | 704×396 | **x4 (chosen)** | 2816×1584 | 27.4 |
| Kono Oto Tomare! 1 | 1280×720 | x2 | 2560×1440 | 14.8 |
| **Kono Oto Tomare! 1** | 1280×720 | **x3 (chosen)** | 3840×2160 | 12.0 |

Bleach, x4 ([before](kareler/once/bleach-396p.jpg)):

[![Bleach, frame upscaled x4](kareler/sonra/bleach-x4.jpg)](kareler/sonra/bleach-x4.jpg)

Kono Oto Tomare!, x3, 4K ([before](kareler/once/kono-720p.jpg)):

[![Kono Oto Tomare!, 4K frame](kareler/sonra/kono-x3-4k.jpg)](kareler/sonra/kono-x3-4k.jpg)

Close-up crops (left to right: source, x2, chosen scale):

![Bleach close-up](kareler/karsilastirma/bleach.jpg)
![Kono Oto Tomare! close-up](kareler/karsilastirma/kono.jpg)

- Jagged edges and compression artifacts are clearly reduced; eyes and lines were not damaged in these scenes.
- Text and logos burned into the picture get sharper too; they are not removed.
- **Full Bleach episode at x4 (measured):** 24.8 minutes, 23.6 fps on average, while Kono was being processed at the same time. All frames are present except the last 2; timing and audio match the source.
- **Full Kono Oto Tomare! episode at x3, 4K (measured):** 54.8 minutes, 10.5 fps on average; Bleach was also being processed for the first 25 minutes, and short tests were run after that. All frames are present except the last 2; timing and audio match the source.

- **Colour tag:** The sources of these episodes had no colour tag, and Video2X doesn't add one. With untagged video the player guesses the colour standard and can get it wrong for an old video that has been upscaled. The tags on these outputs were added afterwards, without re-encoding (Bleach BT.601, Kono BT.709); the ready-made script now does this itself.

## Google Colab test

> Tested with a **Google AI Pro student subscription**. Monthly allowance: **800 compute units**. A GPU keeps using units for as long as it is connected, even when idle, and the A100 is not always available.

Same clip, same model weights, run with PyTorch (`torch.compile`, fp16) on NVIDIA GPUs. Script: [betikler/colab_olcum.py](betikler/colab_olcum.py). Speeds include reading and saving the video.

| GPU | fps | 24 min episode (estimate) | Cost |
|---|---|---|---|
| **A100 40 GB (x264 veryfast CRF 16)** | **39.3** | **~15 min** | 9.59 units per hour, ~2.3 per episode |
| A100 40 GB (x264 medium CRF 16) | 16.8 | ~34 min | ~5.5 per episode |
| L4 (NVENC H.264) | 9.1 | ~1 h 5 min | 2.73 units per hour, ~3 per episode |
| L4 (x264 medium CRF 16) | 8.3 | ~1 h 10 min | |
| T4 (NVENC H.264) | 2.9 | ~3 h 20 min | 1.32 units per hour |
| G4 | not measured | | very hard to get: tried almost every day since 23 December 2026, never available (last try 29 December 2026) |

- Picture quality is on par with Video2X: SSIM 0.994 (A100 veryfast 0.994, medium 0.994).
- On the A100 the model alone runs at 43.5 fps. It has no NVENC, so encoding runs on the CPU (12 vCPUs); at `medium` the bottleneck is the CPU, not the GPU. Script: [betikler/colab_olcum_a100.py](betikler/colab_olcum_a100.py).
- Part of the difference from the RX 9070 XT comes from the software (Video2X/Vulkan versus PyTorch/CUDA), so this is not a direct race between the cards.
- Processing 8 frames at a time instead of 1 didn't speed up the L4 (6.7 → 6.4 fps): the limit is compute, not memory.
- Upload and download are not included in the times (episode ~350 MB, 4K output ~2 GB).

### All models (A100)

[![All models on a Bleach frame, with estimated times](kareler/karsilastirma/modeller-bleach.jpg)](kareler/karsilastirma/modeller-bleach.jpg)

The frames are from Bleach 208 (704×396). The times are not for this episode: they are estimates for upscaling a 24-minute **1080p** episode to 4K. Click the image to enlarge it.

The upscaling models that ship with Video2X, 1080p → 4K, PyTorch. Output of the x4 models was downscaled to 4K. The "with encoding" column uses x264 veryfast CRF 16; times are estimates for a 24-minute episode.

| Model | Model only (fps) | With encoding (fps) | Episode (estimate) |
|---|---|---|---|
| **Real-ESRGAN `realesr-animevideov3` x2** | 43.5 | **39.3** | **~15 min** |
| Real-ESRGAN `realesr-animevideov3` x4 | 45.8 | 36.7 | ~16 min |
| Real-CUGAN nose x2 | 27.5 | 25.6 | ~22 min |
| Real-CUGAN se x2 | 26.8 | 25.0 | ~23 min |
| Real-CUGAN pro x2 | 26.8 | 24.9 | ~23 min |
| Real-CUGAN se x2, strong denoising (denoise3x) | 26.7 | | ~21 min (model only) |
| Real-CUGAN se x4 | 20.4 | 19.6 | ~29 min |
| Real-ESRGAN `realesr-generalv3` x4 | 24.2 | 23.0 | ~25 min |
| Real-ESRGAN `realesr-generalv3-wdn` x4 | 24.1 | | ~24 min (model only) |
| Real-ESRGAN `realesrgan-plus-anime` x4 | 4.3 | | ~2 h 15 min (model only) |
| Real-ESRGAN `realesrgan-plus` x4 | 0.84 | | ~11 h 20 min (model only) |

![Naruto, all models](kareler/karsilastirma/modeller-naruto.jpg)
![Super no Ura, all models](kareler/karsilastirma/modeller-super.jpg)

- On a clean 1080p source the difference between models is very small; picking the fastest is enough.
- On a heavily compressed source, `realesr-animevideov3` is among the best at cleaning up artifacts; Real-CUGAN se/pro are softer and closer to the source, and the `plus` models can add scribbles to thin lines that aren't in the source.
- PSNR/SSIM are left out on purpose: plain bicubic scored the highest PSNR in this test, so the metric doesn't reflect visible quality.
- Scripts: [betikler/colab_tum_modeller.py](betikler/colab_tum_modeller.py), [betikler/colab_ncnn.py](betikler/colab_ncnn.py).

### How do I run it on Colab?

1. Open a new notebook at [colab.research.google.com](https://colab.research.google.com) and pick a GPU under **Runtime → Change runtime type**.
2. In the file panel on the left, upload a 10-20 second 1080p clip to `/content`, named `klip.mp4`.
3. Run this in a cell (`colab_olcum_a100.py` for the A100, `colab_olcum.py` for the L4 and T4):

```
!git clone --depth 1 https://github.com/ssahisn7/anime-4k-upscale-realesrgan-video2x /content/depo
!wget -q -O /content/m.bin https://github.com/k4yt3x/video2x/raw/6.4.0/models/realesrgan/realesr-animevideov3-x2.bin
!python /content/depo/betikler/colab_olcum_a100.py
```

4. When you're done, choose **Runtime → Disconnect and delete runtime**; otherwise it keeps using units.

These are speed benchmark scripts: the output has no audio, they assume 23.976 fps, and they repeat the clip several times for the measurement. The measurements here were made with Colab's command-line tool; the notebook cell above has not been tested separately.

## Classic model or plus-anime?

![Source, animevideov3 x4, Real-CUGAN se x2, plus-anime x4](kareler/karsilastirma/bleach-dort-model.jpg)

Left to right: source, `realesr-animevideov3` x4, Real-CUGAN se x2 (conservative), `realesrgan-plus-anime` x4.

> **Our view:** `plus-anime` x4 looks sharper and nicer, but the quality gap to the classic `animevideov3` x4 isn't worth the trouble on an RX 9070 XT. If you have spare Google Colab units to use up, it can be done on an A100.

| 24 min episode, `plus-anime` x4 (estimate) | RX 9070 XT | A100 |
|---|---|---|
| 396p source (like Bleach) | ~1 h 50 min | ~20 min, ~3 units |
| 1080p source | ~13 h | ~2 h 15 min, ~22 units |

Times were estimated from short-clip speed, scaled by pixel count; the A100 figures don't include video encoding.

**Does it change the colours?** Average saturation in two 10-second clips from Bleach 208 (RX 9070 XT, Video2X):

| Clip | Source | animevideov3 x4 | Real-CUGAN se x2 | plus-anime x4 |
|---|---|---|---|---|
| Yoruichi | 30.6 | 31.3 | 31.1 | 30.6 |
| Veranda | 10.0 | 10.8 | 10.0 | 10.0 |

`plus-anime` looks more vivid, but its saturation is the same as the source; the difference comes from sharp, dark lines. None of them produces a colour difference as large as Anizium's.

## Adore test (renarchi)

We tried [renarchi's Adore model](https://github.com/renarchi/Re-SISR) with DirectML on the same GPU (RX 9070 XT). **Result: we are staying with `animevideov3`, and Adore was not added to the tool.** Adore is slightly faster at 1080p, but its picture is less clean on most sources. It also only upscales 2x, so 480p and 720p sources do not reach 4K.

24-second clips, duplicate skipping on, x264 encoding included:

| Source | `animevideov3` | Adore | Blind viewing preference |
|---|---|---|---|
| 1080p, motion (*Kobayashi* S1) | 25.0 fps → 2160p | 25.4 fps → 2160p | `animevideov3`, small difference |
| 1080p, dark (*DanMachi III* OVA) | 23.1 fps → 2160p | 25.5 fps → 2160p | Adore, small difference |
| 720p (*Kobayashi* S1) | 35.5 fps → 2160p | 70.5 fps → 1440p | `animevideov3`, large difference |
| 568p (*Witch Craft Works* OVA) | 20.8 fps → 2272p | 79.6 fps → 1136p | `animevideov3`, large difference |
| 400p (*Hori-san to Miyamura-kun*) | 101.3 fps → 1600p | 352.3 fps → 800p | `animevideov3`, small difference |

Speeds below 1080p are not a like-for-like comparison: Adore produces fewer pixels there. On a separate 1-minute 1080p clip (*Kobayashi* S2), `animevideov3` ran at 31.5 fps and Adore at 34.3 fps; with skipping off, 24.4 and 32.8. Not measured on a full episode.

![Source, animevideov3 and Adore on five sources](kareler/karsilastirma/adore-kaynaklar.jpg)

![1080p source, animevideov3 and Adore](kareler/karsilastirma/adore.jpg)

- **`animevideov3`:** smoother lines, better removal of compression artifacts and jagged edges; it thickens lines and flattens fine textures a little.
- **Adore:** thinner lines, closer to the source, and better at keeping fine highlights in the dark scene; artifacts and jagged edges remain at low resolutions.
- **Blind viewing:** an AI model (Gemini 4 Neon) watched 10-second side-by-side clips without model names and with the sides mixed. There is one clip per source, so this is not a definitive ranking.
- Fallin (fp16), the same author's earlier model, did not work on DirectML: no error, but it enlarged the picture without improving it.

It is great to see a Turkish developer build a model at this level. Congratulations to renarchi; we look forward to what comes next. 👏

## Bleach 208: source, x4 and Anizium 1440p

![Source, x4, Anizium](kareler/karsilastirma/bleach-uclu.jpg)

Left to right: 704×396 source, our x4, Anizium 1440p. Colour difference measured over 14 scenes: Anizium did the SD → HD colour standard conversion correctly, but on top of that its colours are **~26% more saturated** than this source. For Super no Ura it was also 15-18% higher. Because the sources are different copies, we can't be sure it is a filter without comparing against the official broadcast.

The Anizium version is clearly sharper despite its lower resolution. The most likely reason is the starting source: ours is 704×396 and the whole episode is 54 MB. A model can't bring back detail that isn't in the source; if you have a better copy, use that first.

## Usage

### Requirements

- **Video2X 6.4.0:** [official release page](https://github.com/k4yt3x/video2x/releases/tag/6.4.0), `video2x-windows-amd64.zip`
- **FFmpeg:** [ffmpeg.org](https://ffmpeg.org/download.html), `ffmpeg.exe` and `ffprobe.exe`
- **Real-ESRGAN (only for the old method):** [xinntao/Real-ESRGAN](https://github.com/xinntao/Real-ESRGAN)

### Fastest: DirectML

Put the contents of [betikler/directml](betikler/directml) in a folder and add FFmpeg:

```
directml_kur.bat
directml_kur.ps1
directml_buyut.bat
directml_buyut.py
modeller\
tools\ffmpeg\bin\ffmpeg.exe
tools\ffmpeg\bin\ffprobe.exe
```

1. Run `directml_kur.bat` once ("kur" = install). It downloads Python, ONNX Runtime DirectML and NumPy from python.org and PyPI, verifies their SHA-256 hashes and unpacks them into this folder only (`tools\python`); nothing is installed system-wide.
2. Drag a video (or several) onto `directml_buyut.bat`.

- **First question, scale (*Olcek*):** Enter = automatic (x4 up to 600 lines, x3 up to 800, x2 above that).
- **Second question, skip repeated frames?** Enter or E = yes (faster), H = no, upscale every frame.
- **Third question, see a 15-second sample first?** With E, it upscales 15 seconds from the middle of the video with your settings (~15 s on an RX 9070 XT) and opens them in your player: source colours on the left, vivid on the right. After watching, you decide: `K` = source colours, `C` = vivid, a number from `5` to `50` = a new sample at that percentage, `I` = cancel. With several videos, the sample comes from the first one and the choice applies to all.
- **Without a sample, make colours 20% more vivid?** Enter or H = no, keep the source colours; E = yes. Vivid outputs get `_canli` in the file name (`_canli35` and so on at other percentages).
- Without questions: `directml_buyut.bat -Olcek 0 -Atla e -Canli h episode.mkv` (`e` = yes, `h` = no; `-Canli` also takes a percentage from 0 to 50)
- Audio is copied. For `.mkv` sources, subtitles and attachments are copied too; it warns about subtitles that can't go into `.mp4`.
- Output is `output\<name>_directml_x2.mp4`; existing outputs are not overwritten. If the frame count or timing doesn't match the source, it doesn't print `[TAMAM]` ("done") and deletes the partial file.
- The files in `modeller\` were generated from Real-ESRGAN's official weights with `model_yap.py`.

If you'd rather not use DirectML, `betikler/video2x_hizli.ps1` works with the Video2X folder layout: `powershell -ExecutionPolicy Bypass -File video2x_hizli.ps1 -Girdi episode.mkv -Cikti episode_4k.mkv` (`-Girdi` = input, `-Cikti` = output)

### Video2X

Set up a folder like this, with the scripts from [betikler](betikler), then drag a video (or several) onto `video2x_buyut.bat`:

```
video2x_buyut.bat
video2x_buyut.ps1
tools\video2x\video2x.exe        (put the entire ZIP contents in this folder)
tools\ffmpeg\bin\ffmpeg.exe
tools\ffmpeg\bin\ffprobe.exe
```

- **It asks for the scale:** press Enter to choose based on the source: x4 up to 600 lines, x3 up to 800, x2 above that. Or type 2, 3 or 4; if the output would exceed 2400 lines, the scale is reduced. To skip the question: `video2x_buyut.bat -Olcek 4 episode.mkv` (`-Olcek` is the scale, 0 = automatic).
- **Colour tag:** if the source has none, one is added without re-encoding (BT.601 is assumed up to 576 lines, BT.709 above).
- With several videos, two are processed at a time and the next one starts when one finishes.
- Output is `output\<name>_video2x_x2.mp4` (or x3, x4; `.mkv` if the source is `.mkv`); existing outputs are not overwritten.
- Frames are compared with the source: if any are missing other than up to 5 at the very end, or if timing has shifted, it doesn't print `[TAMAM]` ("done"). It warns about audio drift.
- Tested with short clips: 396p x2/x3/x4, 720p x3, 1080p x2.

By hand, without the script (`-s` is the scale: 2, 3 or 4):

```
video2x.exe -i episode.mkv -o episode_x4.mkv -p realesrgan -s 4 --realesrgan-model realesr-animevideov3 -c libx264 -e crf=16 -e preset=medium
```

### Old method

Put `betikler/video_buyut.bat` in the Real-ESRGAN folder (next to `realesrgan-ncnn-vulkan.exe`, `models\` and `tools\ffmpeg\bin\`) and drag the video onto it: model `1`, scale `2`, duration `0`. The two frame counts at the end must match. `video_buyut.eski.bat` is kept only for comparison.

## License

The scripts and text are shared under the [MIT license](LICENSE): you may use, modify and distribute them. The anime frames are not covered by this license. Video2X, the Real-ESRGAN program and FFmpeg are not included in the repository and are subject to their own licenses. The models in `betikler/directml/modeller` are converted from the Real-ESRGAN weights and are under the [BSD-3-Clause license](betikler/directml/modeller/LISANS-Real-ESRGAN.txt).

The frames are from the anime "Super no Ura de Yani Suu Futari", "Naruto Shippuuden: Sunny Side Battle", "Bleach" and "Kono Oto Tomare!" and are for technical comparison only; the rights belong to their owners. There are no videos in this repository.
