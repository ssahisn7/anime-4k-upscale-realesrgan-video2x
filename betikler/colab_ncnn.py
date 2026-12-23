# ncnn modellerini (Video2X ile gelenler) PyTorch'ta calistiran kucuk yorumlayici
import numpy as np, torch, torch.nn as nn, torch.nn.functional as F
class Ncnn(nn.Module):
    def __init__(s,yol):
        super().__init__(); b=open(yol+".bin","rb").read(); o=0; s.k=[]; s.w=nn.ParameterList()
        def ham(n):
            nonlocal o
            a=np.frombuffer(b,np.float32,n,o); o+=4*n; return torch.from_numpy(a.copy())
        def agirlik(n):
            nonlocal o
            t=int(np.frombuffer(b,np.uint32,1,o)[0]); o+=4
            if t==0: return ham(n)
            assert t==0x01306b47,hex(t)
            a=np.frombuffer(b,np.float16,n,o).astype(np.float32); o+=(2*n+3)//4*4; return torch.from_numpy(a.copy())
        def ekle(t): s.w.append(nn.Parameter(t,requires_grad=False)); return len(s.w)-1
        for l in open(yol+".param").read().split("\n")[2:]:
            p=l.split()
            if not p: continue
            t,ni,no=p[0],int(p[2]),int(p[3]); g=p[4:4+ni]; c=p[4+ni:4+ni+no]; d={}
            for x in p[4+ni+no:]:
                a,v=x.split("=",1); d[int(a)]=[float(z) for z in v.split(",")][1:] if int(a)<-23299 else float(v)
            w=[]
            if t in("Convolution","Deconvolution"):
                k=int(d[1]); n=int(d[0]); i=int(d[6])//(n*k*k); a=agirlik(int(d[6])).view(n,i,k,k); w=[ekle(a if t=="Convolution" else a.transpose(0,1).contiguous()),ekle(ham(n))]
            elif t=="InnerProduct": n=int(d[0]); w=[ekle(agirlik(int(d[2])).view(n,-1)),ekle(ham(n))]
            elif t=="PReLU": w=[ekle(ham(int(d[0])))]
            s.k.append((t,g,c,d,w))
        assert o==len(b),(o,len(b)); s.giris=s.k[0][2][0]; s.cikis=s.k[-1][2][0]
        son={}
        for i,(t,g,c,d,w) in enumerate(s.k):
            for x in g: son[x]=i
        s.sil=[[x for x in son if son[x]==i] for i in range(len(s.k))]
    def forward(s,x):
        v={s.giris:x}
        def akt(y,d):
            a=int(d.get(9,0))
            return y if a==0 else F.relu(y) if a==1 else F.leaky_relu(y,d[-23310][0]) if a==2 else torch.sigmoid(y)
        for i,(t,g,c,d,w) in enumerate(s.k):
            if t=="Input": continue
            a=[v[z] for z in g]; q=a[0]
            if t=="Split":
                for z in c: v[z]=q
            else:
                if t=="Convolution": y=akt(F.conv2d(q,s.w[w[0]],s.w[w[1]],int(d.get(3,1)),int(d.get(4,0))),d)
                elif t=="Deconvolution": y=akt(F.conv_transpose2d(q,s.w[w[0]],s.w[w[1]],int(d.get(3,1)),int(d.get(4,0))),d)
                elif t=="InnerProduct": y=akt(F.linear(q.flatten(1),s.w[w[0]],s.w[w[1]]),d)
                elif t=="PReLU": y=F.prelu(q,s.w[w[0]])
                elif t=="Pooling": y=q.mean((2,3))
                elif t=="BinaryOp":
                    r=a[1]
                    if r.dim()==2: r=r[:,:,None,None]
                    y=q*r if int(d.get(0,0))==2 else q+r
                elif t=="Eltwise": y=q*d[-23301][0]+a[1]*d[-23301][1]
                elif t=="Concat": y=torch.cat(a,1)
                elif t=="Crop":
                    (h,_),(eh,_)=d[-23309],d[-23310]; h=int(h);eh=-int(eh); y=q[:,:,h:q.shape[2]-eh,h:q.shape[3]-eh]
                elif t=="Interp": y=F.interpolate(q,scale_factor=d[1],mode="nearest" if d[0]==1 else "bicubic")
                elif t=="PixelShuffle": y=F.pixel_shuffle(q,int(d[0]))
                elif t=="Clip": y=q.clamp(0,1)
                v[c[0]]=y
            for z in s.sil[i]: v.pop(z,None)
        return v[s.cikis]
class Buyut(nn.Module):                      # N,3,H,W 0-1 -> N,3,H*olcek,W*olcek
    def __init__(s,yol,olcek):
        super().__init__(); s.n=Ncnn(yol); s.o=olcek; s.p={2:18,3:14,4:19}[olcek] if "cugan" in yol else 0
    def forward(s,x):
        y=s.n(F.pad(x,(s.p,)*4,mode="reflect") if s.p else x)
        if s.p and s.o==4: y=y+F.interpolate(x,scale_factor=4.0,mode="nearest")
        return y
