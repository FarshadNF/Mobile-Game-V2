$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
Add-Type -ReferencedAssemblies @([System.Drawing.Bitmap].Assembly.Location,[System.Drawing.Rectangle].Assembly.Location) @'
using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;
public static class FarmMap33 {
    private const int W=1024,H=1536;
    private static double Hash(int x,int y) {
        uint h=(uint)(x*374761393) + (uint)(y*668265263) + 0x9E3779B9u;
        h=(h^(h>>13))*1274126177u;h^=h>>16;
        return (h&0xffff)/65535.0;
    }
    private static double Noise(double x,double y,int scale) {
        double xx=x/scale,yy=y/scale;int ix=(int)Math.Floor(xx),iy=(int)Math.Floor(yy);
        double u=xx-ix,v=yy-iy;u=u*u*(3-2*u);v=v*v*(3-2*v);
        double a=Hash(ix,iy)*(1-u)+Hash(ix+1,iy)*u;
        double b=Hash(ix,iy+1)*(1-u)+Hash(ix+1,iy+1)*u;
        return (a*(1-v)+b*v)*2-1;
    }
    private static double Clamp(double x) {return Math.Max(0,Math.Min(1,x));}
    private static byte Mix(byte a,double b,double t) {return (byte)Math.Max(0,Math.Min(255,Math.Round(a*(1-t)+b*t)));}
    private static double[] Centers(Bitmap guide) {
        double[] c=new double[H];bool[] valid=new bool[H];
        for(int y=0;y<H;y++) {
            double sum=0;int count=0;
            for(int x=0;x<W;x++) {
                Color p=guide.GetPixel(x,y);
                if(p.R==150 && p.G==110 && p.B==60) {sum+=x;count++;}
            }
            if(count>=15) {c[y]=sum/count;valid[y]=true;}
        }
        int first=-1,last=-1;for(int y=0;y<H;y++) if(valid[y]) {first=y;break;}
        for(int y=H-1;y>=0;y--) if(valid[y]) {last=y;break;}
        if(first<0) throw new Exception("No guide trail pixels");
        for(int y=0;y<first;y++) c[y]=c[first];
        for(int y=last+1;y<H;y++) c[y]=c[last];
        int prior=first;
        for(int y=first+1;y<=last;y++) if(valid[y]) {
            for(int k=prior+1;k<y;k++) c[k]=c[prior]+(c[y]-c[prior])*(k-prior)/(y-prior);
            prior=y;
        }
        double[] smooth=new double[H];
        for(int y=0;y<H;y++) {double sum=0;int n=0;for(int k=Math.Max(0,y-3);k<=Math.Min(H-1,y+3);k++){sum+=c[k];n++;}smooth[y]=sum/n;}
        return smooth;
    }
    public static double Render(int page,string guidePath,string blankPath,string previousPath,string outputPath,double previousTop) {
        using(Bitmap guide=new Bitmap(guidePath))
        using(Bitmap blank=new Bitmap(blankPath))
        using(Bitmap dst=new Bitmap(W,H,PixelFormat.Format32bppArgb)) {
            using(Graphics g=Graphics.FromImage(dst)) g.DrawImage(blank,0,0,W,H);
            double[] center=Centers(guide);
            if(page>1) {
                double shift=previousTop-center[H-1];
                for(int y=H-110;y<H;y++) center[y]+=shift*(y-(H-110))/109.0;
            }
            BitmapData data=dst.LockBits(new Rectangle(0,0,W,H),ImageLockMode.ReadWrite,PixelFormat.Format32bppArgb);
            byte[] raw=new byte[data.Stride*H];Marshal.Copy(data.Scan0,raw,0,raw.Length);
            using(Bitmap prev=page>1?new Bitmap(previousPath):null) {
                if(prev!=null) for(int y=H-110;y<H;y++) {
                    double t=(y-(H-110))/109.0;
                    for(int x=0;x<W;x++) {
                        Color p=prev.GetPixel(x,H-1-y);int i=y*data.Stride+x*4;
                        raw[i]=Mix(raw[i],p.B,t);raw[i+1]=Mix(raw[i+1],p.G,t);raw[i+2]=Mix(raw[i+2],p.R,t);
                    }
                }
                int layout=(page-1)%3;
                int[,] stops=layout==0?new int[,] {{512,1350},{250,1050},{676,755},{470,385}}:
                            layout==1?new int[,] {{610,1350},{805,1025},{370,740},{570,385}}:
                                      new int[,] {{410,1350},{212,1020},{626,725},{775,400}};
                for(int y=0;y<H;y++) for(int x=0;x<W;x++) {
                    double d=Math.Abs(x-center[y]);
                    double rough=2.1*Noise(x,y+page*H,19);
                    double width=32.5+rough;
                    double alpha=Clamp((width+3-d)/6.0);
                    for(int s=0;s<4;s++) {
                        double dx=(x-stops[s,0])/(s==3?62.0:54.0);
                        double dy=(y-stops[s,1])/(s==3?48.0:43.0);
                        double ring=Math.Sqrt(dx*dx+dy*dy);
                        alpha=Math.Max(alpha,Clamp((1.06-ring)/0.12));
                    }
                    if(alpha<=0) continue;
                    double n=8*Noise(x,y+page*H,27)+4*Noise(x,y+page*H,8)+1.4*Noise(x,y+page*H,2);
                    double shade=-7*Clamp((d-22)/12.0);
                    int i=y*data.Stride+x*4;
                    raw[i]=Mix(raw[i],76+n*0.68+shade,alpha);
                    raw[i+1]=Mix(raw[i+1],138+n+shade,alpha);
                    raw[i+2]=Mix(raw[i+2],194+n+shade,alpha);
                }
                if(prev!=null) for(int x=0;x<W;x++) {
                    Color p=prev.GetPixel(x,0);int i=(H-1)*data.Stride+x*4;
                    raw[i]=p.B;raw[i+1]=p.G;raw[i+2]=p.R;raw[i+3]=255;
                }
            }
            Marshal.Copy(raw,0,data.Scan0,raw.Length);dst.UnlockBits(data);
            dst.Save(outputPath,ImageFormat.Png);
            return center[0];
        }
    }
}
'@
$src='F:\Mobile Game V2\.task33_tmp'
$dest='F:\Mobile Game V2\assets\art_inbox'
$prior=$null;$top=0.0
foreach($page in 1..6) {
    $guide=1+(($page-1)%3)
    $output=Join-Path $dest ("mapw_1_$page.png")
    $top=[FarmMap33]::Render($page,(Join-Path $dest ("map_guide_$guide.png")),(Join-Path $src ("p${page}_blank.png")),$prior,$output,$top)
    $prior=$output
    Write-Output "page=$page guide=$guide top_center=$([math]::Round($top,1)) output=$output"
}
