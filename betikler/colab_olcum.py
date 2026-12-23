# realesr-animevideov3-x2 (ncnn agirliklari) PyTorch ile: hiz olcumu ve 1080p -> 4K donusum (NVIDIA, Colab)
# Gerekenler: /content/klip.mp4 (1080p) ve /content/m.bin (Video2X models/realesrgan/realesr-animevideov3-x2.bin)
import numpy as np, torch, torch.nn as nn, torch.nn.functional as F, subprocess as sp, threading, queue, time, os, sys, json
W,H=1920,1080; KL="/content/klip.mp4"
def yukle(p):
    b=open(p,"rb").read(); o=0; L=[]
    def al(n,t):
        nonlocal o
        s=n*np.dtype(t).itemsize; a=np.frombuffer(b,t,n,o).astype(np.float32); o+=(s+3)//4*4; return torch.from_numpy(a.copy())
    for i in range(18):
        ci=3 if i==0 else 64; co=48 if i==17 else 64
        assert int(np.frombuffer(b,np.uint32,1,o)[0])==0x01306b47; o+=4
        c=nn.Conv2d(ci,co,3,padding=1); c.weight.data=al(co*ci*9,np.float16).view(co,ci,3,3); c.bias.data=al(co,np.float32); L.append(c)
        if i<17: p_=nn.PReLU(64); p_.weight.data=al(64,np.float32); L.append(p_)
    assert o==len(b); return nn.Sequential(*L)
class Ag(nn.Module):
    def __init__(s): super().__init__(); s.g=yukle("/content/m.bin")
    def forward(s,u):                       # u: N,H,W,3 uint8
        x=u.permute(0,3,1,2).to(torch.float16).div(255).contiguous(memory_format=torch.channels_last)
        y=F.pixel_shuffle(s.g(x),4)+F.interpolate(x,scale_factor=4.0,mode="nearest")
        r=F.interpolate(y,scale_factor=.5,mode="bicubic",align_corners=False).float().clamp(0,1)
        R,G,B=r[:,0],r[:,1],r[:,2]; Y=.2126*R+.7152*G+.0722*B
        cb=F.avg_pool2d(((B-Y)/1.8556)[:,None],2)[:,0]; cr=F.avg_pool2d(((R-Y)/1.5748)[:,None],2)[:,0]
        n=u.shape[0]; q=lambda a,m,k:(a*m+k+.5).clamp(0,255).to(torch.uint8).reshape(n,-1)
        return torch.cat([q(Y,219,16),q(cb,224,128),q(cr,224,128)],1)   # yuv420p, bt709 tv
def coz(tekrar=0): return sp.Popen(["ffmpeg","-v","error","-stream_loop",str(tekrar),"-i",KL,"-map","0:v","-vf","scale=in_color_matrix=bt709:flags=accurate_rnd+full_chroma_int+bicubic","-pix_fmt","rgb24","-fps_mode","passthrough","-f","rawvideo","-"],stdout=sp.PIPE,bufsize=1<<24)
E={"x264":["-c:v","libx264","-preset","medium","-crf","16"],"nvenc":["-c:v","h264_nvenc","-preset","p5","-tune","hq","-rc","vbr","-cq","18","-b:v","0"],"hevc":["-c:v","hevc_nvenc","-preset","p5","-tune","hq","-rc","vbr","-cq","18","-b:v","0"]}
def kod(ad,cik): return sp.Popen(["ffmpeg","-v","error","-y","-f","rawvideo","-pix_fmt","yuv420p","-s","3840x2160","-r","24000/1001","-i","-",*E[ad],"-pix_fmt","yuv420p","-colorspace","bt709","-color_primaries","bt709","-color_trc","bt709","-color_range","tv",cik],stdin=sp.PIPE,bufsize=0)
def uctan_uca(m,ad,cik,B,tekrar):
    q1,q2=queue.Queue(4),queue.Queue(4); d=coz(tekrar); e=kod(ad,cik); N=W*H*3; hata=[]
    def oku():
        while True:
            b=d.stdout.read(N*B); n=len(b)//N
            if n: q1.put(torch.frombuffer(bytearray(b[:n*N]),dtype=torch.uint8).view(n,H,W,3).pin_memory())
            if n<B: q1.put(None); return
    def yaz():
        try:
            while (x:=q2.get()) is not None:
                y,ev=x; ev.synchronize(); e.stdin.write(memoryview(y.numpy()).cast("B"))
            e.stdin.close()
        except Exception as h:
            hata.append(repr(h))
            while q2.get() is not None: pass
    t=time.time(); a=[threading.Thread(target=f) for f in(oku,yaz)]; [x.start() for x in a]; k=0
    while (x:=q1.get()) is not None:
        with torch.inference_mode(): y=m(x.cuda(non_blocking=True)).to("cpu",non_blocking=True)
        ev=torch.cuda.Event(); ev.record(); q2.put((y,ev)); k+=len(x)
    q2.put(None); [x.join() for x in a]; r=e.wait(); s=time.time()-t
    print(f"UCTAN {ad}: {k} kare {s:.1f} sn {k/s:.2f} kare/sn rc {r} {hata}",flush=True); return k/s
if __name__=="__main__":
    print(sp.getoutput("nvidia-smi --query-gpu=name,memory.total,driver_version --format=csv,noheader"),"| vCPU",os.cpu_count(),"|",sp.getoutput("lscpu | grep 'Model name'"),"| torch",torch.__version__,"|",sp.getoutput("ffmpeg -version | head -1")[:40],flush=True)
    torch.backends.cudnn.benchmark=True
    m=Ag().cuda().half().eval().to(memory_format=torch.channels_last)
    d=coz(); f=np.frombuffer(d.stdout.read(),np.uint8).reshape(-1,H,W,3); print("klip kare",len(f),flush=True)
    G=torch.from_numpy(f[:64].copy()).cuda()
    def hiz(m,B,s=4):
        with torch.inference_mode():
            for _ in range(3): m(G[:B])
            torch.cuda.synchronize(); t=time.time(); n=0
            while time.time()-t<s:
                for i in range(0,64-B+1,B): m(G[i:i+B]); n+=B
                torch.cuda.synchronize()
            return n/(time.time()-t)
    r={}
    for B in (1,2,4,8):
        try: r[B]=hiz(m,B); print(f"MODEL duz B={B}: {r[B]:.2f} kare/sn",flush=True)
        except torch.OutOfMemoryError: print("bellek yetmedi",B); torch.cuda.empty_cache(); break
    B=max(r,key=r.get); c=torch.compile(m)
    try: x=hiz(c,B); print(f"MODEL compile B={B}: {x:.2f} kare/sn",flush=True); m=c if x>r[B]*1.02 else m
    except Exception as h: print("compile olmadi",repr(h)[:200])
    print("en cok bellek GB",round(torch.cuda.max_memory_allocated()/1e9,1))
    for ad in("nvenc","hevc"): uctan_uca(m,ad,f"/content/{ad}.mp4",B,int(sys.argv[1]) if len(sys.argv)>1 else 2)
    uctan_uca(m,"x264","/content/x264.mp4",B,0)
