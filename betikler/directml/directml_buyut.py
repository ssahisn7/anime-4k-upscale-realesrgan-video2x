import sys, os, json, time, queue, threading, ctypes, subprocess as sp
from fractions import Fraction
from pathlib import Path
import numpy as np, onnxruntime as ort
KOK = Path(__file__).resolve().parent
def bul(ad):
    for k in (KOK / "tools/ffmpeg/bin", KOK / "tools/ffmpeg"):
        if (k / ad).exists(): return str(k / ad)
    from shutil import which
    y = which(ad)
    if not y: raise SystemExit(f"[HATA] {ad} bulunamadi: tools\\ffmpeg\\bin klasorune koyun")
    return y
FF, FP = bul("ffmpeg.exe"), bul("ffprobe.exe")
class Hata(Exception): pass
def bilgi(yol):
    r = sp.run([FP, "-v", "error", "-show_entries", "format=start_time:stream=index,codec_type,codec_name,width,height,r_frame_rate,start_time,color_space,color_range:stream_disposition=attached_pic", "-of", "json", yol], capture_output=True)
    if r.returncode: raise Hata("video okunamadi: " + r.stderr.decode("utf-8", "replace").strip())
    j = json.loads(r.stdout.decode("utf-8")); v = [s for s in j["streams"] if s["codec_type"] == "video" and not s.get("disposition", {}).get("attached_pic")]
    if not v: raise Hata("goruntu bulunamadi")
    return j, v[0]
def zamanlar(yol, sira):
    r = sp.run([FP, "-v", "error", "-select_streams", str(sira), "-show_entries", "packet=pts_time", "-of", "csv=p=0", yol], capture_output=True, text=True)
    return np.sort(np.array([float(x.split(",")[0]) for x in r.stdout.split() if x[0] not in "N,"]))
def ayni(a, b, w, h):
    i = 0
    for pw, ph in ((w, h), (w // 2, h // 2), (w // 2, h // 2)):
        n = pw * ph; x, y = a[i:i + n].reshape(ph, pw), b[i:i + n].reshape(ph, pw); i += n
        kh, kw = ph // 4 * 4, pw // 4 * 4; x, y = x[:kh, :kw], y[:kh, :kw]
        q = (np.maximum(x, y) - np.minimum(x, y)).reshape(kh // 4, 4, kw // 4, 4).sum((1, 3), dtype=np.int32); s = q[:-1, :-1] + q[1:, :-1] + q[:-1, 1:] + q[1:, 1:]
        if s.max() > 256 or (s > 128).sum() > (pw // 16) * (ph // 16) * .05: return False
    return True
def denetle(g, c, w, h, s):
    y = g[:w * h].reshape(h, w)
    for i in range(8):
        a, b = h * i // 8, h * (i + 1) // 8
        if abs(float(y[a:b:4, ::4].mean()) - float(c[0, 0, a * s:b * s:4 * s, ::4 * s].mean())) > 12: raise Hata("ekran karti bozuk goruntu uretti (siyah ya da kaymis bolge); surucuyu guncelleyin")
def isle(yol, olcek, atla, canli):
    j, v = bilgi(yol); w, h = v["width"], v["height"]; hiz = Fraction(v["r_frame_rate"])
    if w % 2 or h % 2: raise Hata("tek sayili cozunurluk desteklenmiyor")
    en_cok = 4 if h <= 600 else 3 if h <= 800 else 2
    s = min(olcek, en_cok) if olcek else en_cok
    if olcek and s != olcek: print(f"  Olcek x{olcek} yerine x{s}: cikti 2400 satiri gecmesin diye")
    if w * s > 4096 or h * s > 2400: raise Hata(f"{w}x{h} kaynak bu arac icin fazla buyuk")
    z = zamanlar(yol, v["index"]); n = len(z)
    if n < 2: raise Hata("kareler sayilamadi")
    if np.abs(z - z[0] - np.arange(n) / float(hiz)).max() > .6 / float(hiz): raise Hata("kare hizi degisken; bu arac yalniz sabit kare hizini destekliyor")
    uz = Path(yol).suffix.lower(); uz = uz if uz in (".mp4", ".mkv") else ".mkv"
    ck = KOK / "output"; ck.mkdir(exist_ok=True); son = ck / f"{Path(yol).stem}_directml_x{s}{'_canli' if canli else ''}{uz}"; yarim = son.with_name(son.stem + "_yarim" + uz)
    if son.exists(): print(f"  [ATLANDI] Zaten var: {son.name}"); return True
    cs = v.get("color_space", "unknown"); m = "bt601" if cs in ("smpte170m", "bt470bg") or cs not in ("bt709",) and h <= 576 else "bt709"
    if cs.startswith("bt2020"): raise Hata("HDR kaynak desteklenmiyor")
    et = cs if cs in ("smpte170m", "bt470bg", "bt709") else ("smpte170m" if m == "bt601" else "bt709"); ilk = "smpte170m" if m == "bt601" else "bt709"
    print(f"  {w}x{h} -> {w*s}x{h*s} (x{s}), {n} kare, {float(hiz):.3f} kare/sn, renk {et}, tekrar kareler {'atlanacak' if atla else 'atlanmayacak'}, renkler {'%20 canli' if canli else 'kaynaktaki gibi'}", flush=True)
    so = ort.SessionOptions(); so.enable_mem_pattern = False; so.log_severity_level = 3
    for ad, d in (("H", h), ("W", w), ("H2", h // 2), ("W2", w // 2)): so.add_free_dimension_override_by_name(ad, d)
    ot = ort.InferenceSession(str(KOK / f"modeller/animevideov3-x{s}-{m}.onnx"), so, providers=["DmlExecutionProvider"])
    if "DmlExecutionProvider" not in ot.get_providers(): raise Hata("DirectML acilamadi")
    N, B = w * h, w * h * 3 // 2; durum = {"okunan": 0, "benzersiz": 0, "yazilan": 0}; hata = []; dur = threading.Event(); gq, cq = queue.Queue(8), queue.Queue(8)
    oran = ["-vf", "scale=in_range=pc:out_range=tv"] if v.get("color_range") == "pc" else []
    coz = sp.Popen([FF, "-nostdin", "-v", "error", "-i", yol, "-map", f"0:{v['index']}", *oran, "-fps_mode", "passthrough", "-pix_fmt", "yuv420p", "-f", "rawvideo", "-"], stdout=sp.PIPE, bufsize=B)
    kay = z[0] - float(j["format"].get("start_time") or 0); kay = kay if kay > .0005 else 0
    alt = [x for x in j["streams"] if x["codec_type"] == "subtitle"]; esle = ["-map", "1:a?"]
    if uz == ".mkv": esle += ["-map", "1:s?", "-map", "1:t?"]
    else:
        for x in alt:
            if x["codec_name"] == "mov_text": esle += ["-map", f"1:{x['index']}"]
            else: print(f"  Uyari: {x['codec_name']} altyazi mp4'e konamiyor, atlandi")
    alts = ["-c:s", "copy"] if not (uz == ".mkv" and any(x["codec_name"] == "mov_text" for x in alt)) else ["-c:s", "srt"]
    kod = sp.Popen([FF, "-v", "error", "-y", "-itsoffset", f"{kay:.6f}", "-f", "rawvideo", "-pix_fmt", "nv12", "-s", f"{w*s}x{h*s}", "-framerate", str(hiz), "-i", "-", "-i", yol, "-map", "0:v", *esle, "-map_metadata", "1", "-map_chapters", "1",
        "-vf", f"setparams=range=tv:colorspace={et}:color_primaries={ilk}:color_trc={ilk}", "-c:v", "libx264", "-preset", "medium", "-crf", "16", "-pix_fmt", "yuv420p", "-c:a", "copy", *alts, str(yarim)], stdin=sp.PIPE, bufsize=0)
    def koy(q, x):
        while not dur.is_set():
            try: q.put(x, timeout=.5); return
            except queue.Full: pass
    def al(q):
        while not dur.is_set():
            try: return q.get(timeout=.5)
            except queue.Empty: pass
    def sar(f):
        def g():
            try: f()
            except Exception as e:
                hata.append(str(e) if isinstance(e, Hata) else f"{type(e).__name__}: {e}"); dur.set()
        return g
    def oku():
        son_k, say = None, 0
        while not dur.is_set():
            b = coz.stdout.read(B)
            if len(b) < B: break
            b = np.frombuffer(b, np.uint8); durum["okunan"] += 1
            if atla and son_k is not None and ayni(son_k, b, w, h): say += 1; continue
            if son_k is not None: koy(gq, (son_k, say))
            son_k, say = b, 1; durum["benzersiz"] += 1
        if son_k is not None: koy(gq, (son_k, say))
        koy(gq, None)
    doy = np.array([1.2 if canli else 1.0], np.float16)
    def buyut():
        while (x := al(gq)) is not None:
            g, say = x; y, uv = ot.run(None, {"Y": g[:N].reshape(1, 1, h, w), "UV": g[N:].reshape(1, 2, h // 2, w // 2), "doygunluk": doy}); denetle(g, y, w, h, s); koy(cq, (y, uv, say))
        koy(cq, None)
    def yaz():
        while (x := al(cq)) is not None:
            for _ in range(x[2]):
                for p in x[:2]:
                    mv = memoryview(p).cast("B"); k = 0
                    while k < len(mv): k += kod.stdin.write(mv[k:])
                durum["yazilan"] += 1
    t0 = time.time(); isler = [threading.Thread(target=sar(f), daemon=True) for f in (oku, buyut, yaz)]
    for t in isler: t.start()
    try:
        while any(t.is_alive() for t in isler):
            isler[2].join(2); g = time.time() - t0; y = durum["yazilan"]
            if y: print(f"\r  {y}/{n} (%{100*y/n:.0f})  {y/g:.1f} kare/sn  kalan {(n-y)*g/y/60:.1f} dk   ", end="", flush=True)
    except KeyboardInterrupt: hata.append("durduruldu"); dur.set()
    print()
    if hata: coz.kill(); kod.kill()
    try: kod.stdin.close()
    except OSError: pass
    r2 = kod.wait(); coz.stdout.close(); r1 = coz.wait(); sure = time.time() - t0
    if not hata:
        if r1 or r2: hata.append(f"ffmpeg hatasi (okuma {r1}, kayit {r2})")
        else:
            c = zamanlar(str(yarim), 0)
            if not (durum["okunan"] == durum["yazilan"] == len(c) == n): hata.append(f"kare sayisi tutmuyor: kaynak {n}, okunan {durum['okunan']}, yazilan {len(c)}")
            elif np.abs((c - c[0]) - (z - z[0])).max() > .6 / float(hiz): hata.append("kare zamanlari tutmuyor")
    if hata: yarim.unlink(missing_ok=True); raise Hata("; ".join(hata))
    yarim.rename(son); print(f"  [TAMAM] {son.name}\n  {sure/60:.1f} dk, {n/sure:.1f} kare/sn, buyutulen kare {durum['benzersiz']}/{n} (%{100*durum['benzersiz']/n:.0f})", flush=True); return True
def sor(metin, izin, varsayilan):
    while True:
        try: c = input(metin).strip().lower()
        except EOFError: return varsayilan
        if not c: return varsayilan
        if c in izin: return izin[c]
        print("  Anlasilmadi, tekrar yazin.")
def main():
    a = sys.argv[1:]; olcek = atla = canli = None; dosya = []
    while a:
        x = a.pop(0)
        if x.lower() == "-olcek" and a: olcek = int(a.pop(0))
        elif x.lower() == "-atla" and a: atla = a.pop(0).lower() in ("e", "evet", "1")
        elif x.lower() == "-canli" and a: canli = a.pop(0).lower() in ("e", "evet", "1")
        else: dosya.append(x)
    if not dosya: print("Videolari directml_buyut.bat uzerine surukleyin."); return 1
    if olcek is None: olcek = sor("Olcek (2, 3, 4 ya da Enter = otomatik): ", {"2": 2, "3": 3, "4": 4, "0": 0}, 0)
    if atla is None: atla = sor("Tekrar eden kareler atlansin mi? Atlamak daha hizlidir, cikti ayni uzunlukta kalir. (E/h, Enter = evet): ", {"e": True, "evet": True, "h": False, "hayir": False}, True)
    if canli is None: canli = sor("Renkler %20 canlandirilsin mi? (e/H, Enter = hayir, kaynaktaki gibi kalsin): ", {"e": True, "evet": True, "h": False, "hayir": False}, False)
    try: ctypes.windll.kernel32.SetThreadExecutionState(0x80000001)
    except AttributeError: pass
    kotu = 0
    for i, d in enumerate(dosya, 1):
        print(f"\n[{i}/{len(dosya)}] {Path(d).name}", flush=True)
        try: isle(str(Path(d).resolve()), olcek, atla, canli)
        except Hata as e: kotu += 1; print(f"  [HATA] {e}")
    return 1 if kotu else 0
if __name__ == "__main__": sys.exit(main())
