# Video2X'in butun buyutme modellerini Colab'da olcer. /content altinda: olcum.py (= colab_olcum_a100.py), colab_ncnn.py, klip.mp4 (1080p),
# f_bleach.png, f_naruto.png (ornek kareler), realesrgan/ ve realcugan/ (Video2X deposundaki models klasorunden)
import sys; sys.path.insert(0,"/content")
import olcum as O, time, os
from colab_ncnn import *
from PIL import Image
R="/content/realesrgan/";G="/content/realcugan/models-"
L=[("animevideov3-x2",R+"realesr-animevideov3-x2",2),("cugan-nose-x2",G+"nose/up2x-no-denoise",2),("cugan-se-x2",G+"se/up2x-conservative",2),("cugan-pro-x2",G+"pro/up2x-conservative",2),("cugan-se-dn3-x2",G+"se/up2x-denoise3x",2),("cugan-se-x4",G+"se/up4x-conservative",4),("animevideov3-x4",R+"realesr-animevideov3-x4",4),("generalv3-x4",R+"realesr-generalv3-x4",4),("generalv3-wdn-x4",R+"realesr-generalv3-wdn-x4",4),("plus-anime-x4",R+"realesrgan-plus-anime-x4",4),("plus-x4",R+"realesrgan-plus-x4",4)]
torch.backends.cudnn.benchmark=True
fr=torch.from_numpy(np.frombuffer(O.coz().stdout.read(),np.uint8).reshape(-1,1080,1920,3).copy())
def psnr(a,b): return float(-10*torch.log10(((a-b)**2).mean((1,2,3))).mean())
def ssim(a,b):
    a,b=[(x*torch.tensor([.299,.587,.114],device=x.device)[None,:,None,None]).sum(1,keepdim=True) for x in(a,b)]
    m=lambda x:F.avg_pool2d(x,8,1); ma,mb=m(a),m(b); va,vb,c=m(a*a)-ma**2,m(b*b)-mb**2,m(a*b)-ma*mb
    return float((((2*ma*mb+1e-4)*(2*c+9e-4))/((ma**2+mb**2+1e-4)*(va+vb+9e-4))).mean())
class Tam(nn.Module):
    def __init__(s,m): super().__init__(); s.m=m
    def forward(s,u):
        r=s.m(u.permute(0,3,1,2).to(torch.float16).div(255).contiguous(memory_format=torch.channels_last))
        if s.m.o==4: r=F.avg_pool2d(r,2)
        r=r.float().clamp(0,1); a,g,b=r[:,0],r[:,1],r[:,2]; Y=.2126*a+.7152*g+.0722*b
        cb=F.avg_pool2d(((b-Y)/1.8556)[:,None],2)[:,0]; cr=F.avg_pool2d(((a-Y)/1.5748)[:,None],2)[:,0]
        n=u.shape[0]; q=lambda a,m,k:(a*m+k+.5).clamp(0,255).to(torch.uint8).reshape(n,-1)
        return torch.cat([q(Y,219,16),q(cb,224,128),q(cr,224,128)],1)
os.makedirs("/content/cik",exist_ok=True); im={k:torch.from_numpy(np.array(Image.open(f"/content/f_{k}.png").convert("RGB"))).permute(2,0,1)[None].cuda().half()/255 for k in("bleach","naruto")}; im["super"]=fr[100].permute(2,0,1)[None].cuda().half()/255
dog=(fr[::30].permute(0,3,1,2).float()/255); kuc=F.interpolate(dog,scale_factor=.5,mode="bicubic",antialias=True).clamp(0,1)
hizli=sys.argv[1:]
for ad,y,o in L:
    if hizli and ad not in hizli: continue
    try:
        t0=time.time(); m=Buyut(y,o).cuda().half().eval().to(memory_format=torch.channels_last)
        with torch.inference_mode():
            for k,x in im.items():
                z=m(x).float().clamp(0,1); assert z.shape[-1]==x.shape[-1]*o,(z.shape,x.shape)
                Image.fromarray((z[0]*255+.5).byte().permute(1,2,0).cpu().numpy()).save(f"/content/cik/{k}_{ad}.png",compress_level=1)
            z=torch.cat([(lambda r:F.avg_pool2d(r,2) if o==4 else r)(m(kuc[i:i+1].cuda().half()).float()).clamp(0,1).cpu() for i in range(len(kuc))]); P,S=psnr(z,dog),ssim(z.cuda(),dog.cuda())
            torch.cuda.empty_cache(); torch.cuda.reset_peak_memory_stats(); t=torch.compile(Tam(m)); B=1 if "plus" in ad or o==4 else 4; g=fr[:B].cuda()
            for _ in range(3): t(g)
            torch.cuda.synchronize(); s=time.time(); n=0
            while time.time()-s<5: t(g); torch.cuda.synchronize(); n+=B
            v=n/(time.time()-s)
        print(f"{ad}: {v:.2f} kare/sn | bolum {34357/v/60:.0f} dk | PSNR {P:.2f} SSIM {S:.4f} | bellek {torch.cuda.max_memory_allocated()/1e9:.1f} GB | toplam {time.time()-t0:.0f} sn",flush=True)
        if v>12 and ad!="animevideov3-x2" and "dn3" not in ad and "wdn" not in ad: O.uctan_uca(t,"x264_veryfast",f"/content/{ad}.mp4",B,1)
        del m,t; torch.cuda.empty_cache()
    except Exception as h: print(ad,"HATA",repr(h)[:300],flush=True)
b=F.interpolate(kuc,scale_factor=2,mode="bicubic").clamp(0,1); print(f"duz bicubic: PSNR {psnr(b,dog):.2f} SSIM {ssim(b.cuda(),dog.cuda()):.4f}"); print("HEPSI_TAMAM")
