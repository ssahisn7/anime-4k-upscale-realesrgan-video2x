param([Parameter(Mandatory)][string]$Girdi,[Parameter(Mandatory)][string]$Cikti,[int]$Olcek=2,[int]$Isci=2,[int]$Parca=400,[switch]$TekrarlariKoru,[int]$Hi=256,[int]$Lo=128,[double]$Oran=0.05,[string]$Kok=$PSScriptRoot)
$ErrorActionPreference='Stop'
$v2x="$Kok\tools\video2x\video2x.exe"; $ff="$Kok\tools\ffmpeg\bin\ffmpeg.exe"; $fp="$Kok\tools\ffmpeg\bin\ffprobe.exe"
$b=(& $fp -v error -select_streams v:0 -show_entries stream=width,height,r_frame_rate,avg_frame_rate,color_space -of json $Girdi | Out-String | ConvertFrom-Json).streams[0]
$renk=if($b.color_space -and $b.color_space -ne 'unknown'){$b.color_space}elseif($b.height -le 576){'smpte170m'}else{'bt709'}
$dp=New-Object CodeDom.Compiler.CompilerParameters; $dp.CompilerOptions='/unsafe /optimize+'; $dp.GenerateInMemory=$true; [void]$dp.ReferencedAssemblies.AddRange(@('System.dll','System.Core.dll'))
$ic=[Globalization.CultureInfo]::InvariantCulture
$ilk=((& $fp -v error -select_streams v:0 -show_entries packet=pts_time -of csv=p=0 $Girdi) | ? { $_ -match '^-?\d' } | % { [double]::Parse($_.Split(',')[0],$ic) } | measure -Minimum).Minimum
$bas=[double]::Parse([string](& $fp -v error -show_entries format=start_time -of csv=p=0 $Girdi),$ic)
$kay=[math]::Max([double]0,$ilk-$bas).ToString('0.######',$ic)
Add-Type -CompilerParameters $dp -TypeDefinition @'
using System; using System.IO; using System.Collections.Generic; using System.Collections.Concurrent; using System.Diagnostics; using System.Threading; using System.Text;
public class ParcaIsi { public int No; public int Ilk; public int Adet; public string Giris; public string Cikis; public ManualResetEvent Bitti=new ManualResetEvent(false); }
public static unsafe class Hizli {
  public static volatile Exception Hata; public static int Toplam, Benzersiz;
  static List<Process> surecler=new List<Process>();
  static Process Baslat(string exe,string arg,bool gir,bool cik,string klasor){
    var i=new ProcessStartInfo(exe,arg){UseShellExecute=false,RedirectStandardInput=gir,RedirectStandardOutput=cik,CreateNoWindow=true};
    if(klasor!=null) i.WorkingDirectory=klasor;
    var p=Process.Start(i); lock(surecler) surecler.Add(p); return p; }
  static bool Oku(Stream s,byte[] t){ int k=0; while(k<t.Length){ int n=s.Read(t,k,t.Length-k); if(n<=0){ if(k!=0) throw new Exception("yarim kare"); return false; } k+=n; } return true; }
  static void Bekle(Process p,string ad){ p.WaitForExit(); if(p.ExitCode!=0) throw new Exception(ad+" hata kodu "+p.ExitCode); }
  static bool Duzlem(byte* a,byte* b,int w,int h,int hi,int lo,double oran){
    int asan=0, sinir=(int)((w/16)*(h/16)*oran);
    for(int y=0;y+8<=h;y+=4) for(int x=0;x+8<=w;x+=4){
      int t=0; for(int j=0;j<8;j++){ byte* p=a+(y+j)*w+x; byte* q=b+(y+j)*w+x; for(int i=0;i<8;i++){ int d=p[i]-q[i]; t+=d<0?-d:d; } }
      if(t>hi) return false; if(t>lo && ++asan>sinir) return false; }
    return true; }
  static bool Ayni(byte[] a,byte[] b,int w,int h,int hi,int lo,double oran){
    int y=w*h, c=(w/2)*(h/2);
    fixed(byte* p=a) fixed(byte* q=b) return Duzlem(p,q,w,h,hi,lo,oran)&&Duzlem(p+y,q+y,w/2,h/2,hi,lo,oran)&&Duzlem(p+y+c,q+y+c,w/2,h/2,hi,lo,oran); }
  public static void Calis(string ff,string v2x,string src,string dst,string tmp,int w,int h,int s,string hiz,string renk,string kay,int isci,int parca,bool atla,int hi,int lo,double oran){
    const int DOLGU=6; Hata=null; Toplam=0; Benzersiz=0;
    var say=new List<int>(); var kuyruk=new BlockingCollection<ParcaIsi>(); var sira=new BlockingCollection<ParcaIsi>();
    Action<Exception> boz=delegate(Exception e){ lock(surecler){ if(Hata==null) Hata=e; foreach(var p in surecler) try{ if(!p.HasExited) p.Kill(); }catch{} } };
    var okur=new Thread(delegate(){ try{
      var d=Baslat(ff,"-nostdin -v error -i \""+src+"\" -map 0:v:0 -fps_mode passthrough -pix_fmt yuv420p -f rawvideo -",false,true,null);
      byte[] son=null, yeni=new byte[w*h*3/2]; ParcaIsi is_=null; Process yz=null; int no=0;
      Action kapat=delegate{ for(int i=0;i<DOLGU;i++) yz.StandardInput.BaseStream.Write(son,0,son.Length); yz.StandardInput.Close(); Bekle(yz,"ara kayit"); sira.Add(is_); kuyruk.Add(is_); is_=null; };
      while(Oku(d.StandardOutput.BaseStream,yeni)){
        Toplam++;
        if(atla&&son!=null&&Ayni(son,yeni,w,h,hi,lo,oran)){ lock(say) say[say.Count-1]++; continue; }
        if(is_!=null&&is_.Adet>=parca) kapat();
        if(is_==null){ is_=new ParcaIsi{No=no,Ilk=say.Count,Giris=Path.Combine(tmp,"g"+no+".mkv"),Cikis=Path.Combine(tmp,"c"+no+".mkv")}; no++;
          yz=Baslat(ff,"-v error -y -f rawvideo -pix_fmt yuv420p -s "+w+"x"+h+" -framerate "+hiz+" -i - -c:v libx264 -preset ultrafast -qp 0 -vf setparams=range=tv:colorspace="+renk+":color_primaries="+renk+":color_trc="+renk+" \""+is_.Giris+"\"",true,false,null); }
        yz.StandardInput.BaseStream.Write(yeni,0,yeni.Length); is_.Adet++; lock(say) say.Add(1); Benzersiz++;
        var g=son??new byte[yeni.Length]; son=yeni; yeni=g; }
      Bekle(d,"okuma"); if(is_!=null) kapat();
    }catch(Exception e){ boz(e); } finally{ kuyruk.CompleteAdding(); sira.CompleteAdding(); } });
    var isler=new List<Thread>();
    for(int k=0;k<isci;k++) isler.Add(new Thread(delegate(){ foreach(var p in kuyruk.GetConsumingEnumerable()){ try{
        if(Hata!=null) return;
        var v=Baslat(v2x,"-i \""+p.Giris+"\" -o \""+p.Cikis+"\" -p realesrgan -s "+s+" --realesrgan-model realesr-animevideov3 -c libx264 -e crf=6 -e preset=ultrafast",false,true,Path.GetDirectoryName(v2x));
        v.StandardOutput.ReadToEnd(); Bekle(v,"video2x"); File.Delete(p.Giris);
      }catch(Exception e){ boz(e); } finally{ p.Bitti.Set(); } } }));
    okur.Start(); foreach(var t in isler) t.Start();
    try{
      int W=w*s,H=h*s; var kare=new byte[W*H*3/2];
      var kod=Baslat(ff,"-v error -y -itsoffset "+kay+" -f rawvideo -pix_fmt yuv420p -s "+W+"x"+H+" -framerate "+hiz+" -i - -i \""+src+"\" -map 0:v -map 1:a? "+(dst.EndsWith(".mkv")?"-map 1:s? -c:s copy ":"")+"-c:v libx264 -preset medium -crf 16 -pix_fmt yuv420p -vf setparams=range=tv:colorspace="+renk+":color_primaries="+renk+":color_trc="+renk+" -c:a copy \""+dst+"\"",true,false,null);
      foreach(var p in sira.GetConsumingEnumerable()){
        p.Bitti.WaitOne(); if(Hata!=null) break;
        var d=Baslat(ff,"-nostdin -v error -i \""+p.Cikis+"\" -fps_mode passthrough -frames:v "+p.Adet+" -pix_fmt yuv420p -f rawvideo -",false,true,null);
        for(int i=0;i<p.Adet;i++){ if(!Oku(d.StandardOutput.BaseStream,kare)) throw new Exception("parca "+p.No+": kare eksik "+i+"/"+p.Adet);
          int n; lock(say) n=say[p.Ilk+i]; for(int j=0;j<n;j++) kod.StandardInput.BaseStream.Write(kare,0,kare.Length); }
        Bekle(d,"cozme"); File.Delete(p.Cikis); }
      kod.StandardInput.Close(); if(Hata==null) Bekle(kod,"son kayit");
    }catch(Exception e){ boz(e); }
    okur.Join(); foreach(var t in isler) t.Join();
    if(Hata!=null) throw new Exception(Hata.Message,Hata); }
}
'@
$tmp=Join-Path ([IO.Path]::GetDirectoryName([IO.Path]::GetFullPath($Cikti))) ("_ara_"+[guid]::NewGuid().ToString('N').Substring(0,8)); New-Item -ItemType Directory $tmp | Out-Null
$s=[Diagnostics.Stopwatch]::StartNew()
try{ [Hizli]::Calis($ff,$v2x,[IO.Path]::GetFullPath($Girdi),[IO.Path]::GetFullPath($Cikti),$tmp,$b.width,$b.height,$Olcek,$b.r_frame_rate,$renk,$kay,$Isci,$Parca,(-not $TekrarlariKoru),$Hi,$Lo,$Oran) } finally { Remove-Item -LiteralPath $tmp -Recurse -Force }
$t=$s.Elapsed.TotalSeconds
"toplam $([Hizli]::Toplam) kare, benzersiz $([Hizli]::Benzersiz), sure $([math]::Round($t,1)) sn, $([math]::Round([Hizli]::Toplam/$t,2)) kare/sn"
