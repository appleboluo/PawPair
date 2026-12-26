using System;
using System.IO;
using System.Windows;
using System.Windows.Media;
using System.Windows.Media.Imaging;

public static class Sheet {
    public static BitmapSource Read(byte[] bytes) {
        if(bytes.Length>32000000) throw new InvalidDataException("图片太大，请选择 32 MB 以内的图片。");
        using(var s=new MemoryStream(bytes)){
            var decoder=BitmapDecoder.Create(s,BitmapCreateOptions.DelayCreation,BitmapCacheOption.OnDemand);
            var frame=decoder.Frames[0];
            if((long)frame.PixelWidth*frame.PixelHeight>40000000)throw new InvalidDataException("图片像素过高。");
            var b=new BitmapImage();
            s.Position=0;
            b.BeginInit();b.StreamSource=s;b.CacheOption=BitmapCacheOption.OnLoad;
            if(Math.Max(frame.PixelWidth,frame.PixelHeight)>2048) {
                if(frame.PixelWidth>=frame.PixelHeight)b.DecodePixelWidth=2048;
                else b.DecodePixelHeight=2048;
            }
            b.EndInit();b.Freeze();return b;
        }
    }
    public static BitmapSource[] Parse(BitmapSource input) {
        int w=input.PixelWidth,h=input.PixelHeight;
        if(w<360||h<240||Math.Abs((double)w/h-1.5)>.19) throw new InvalidDataException("请选择横向 3 列 2 行的动作图。");
        var src=new FormatConvertedBitmap(input,PixelFormats.Bgra32,null,0);
        var pixels=new byte[w*h*4];src.CopyPixels(pixels,w*4,0);
        for(int p=0;p<pixels.Length;p+=4) {
            int peak=Math.Max(pixels[p],pixels[p+2]);
            int excess=pixels[p+1]-peak;
            if(excess>18){
                pixels[p+3]=(byte)(pixels[p+3]*Math.Max(0,105-excess)/87);
                pixels[p+1]=(byte)Math.Min(255,peak+8);
            }
        }
        var result=new BitmapSource[6];
        var clear=BitmapSource.Create(w,h,96,96,PixelFormats.Bgra32,null,pixels,w*4);
        for(int i=0;i<6;i++) {
            int x0=(i%3)*w/3,y0=(i/3)*h/2,x1=(1+i%3)*w/3,y1=(1+i/3)*h/2;
            int l=x1,r=x0,t=y1,b=y0,n=0;
            for(int y=y0;y<y1;y++)for(int x=x0;x<x1;x++){
                if(pixels[(y*w+x)*4+3]<100) continue;
                l=Math.Min(x,l);r=Math.Max(x,r);t=Math.Min(t,y);b=Math.Max(b,y);n++;
            }
            double fill=(double)n/((x1-x0)*(y1-y0));
            if(fill<.04||fill>.88)throw new InvalidDataException("第 "+(i+1)+" 格没有识别到完整宠物。请用纯绿底或透明底重新生成。");
            l=Math.Max(l-2,x0);t=Math.Max(t-2,y0);
            result[i]=new CroppedBitmap(clear,new Int32Rect(l,t,Math.Min(x1,r+3)-l,Math.Min(y1,b+3)-t));
            result[i].Freeze();
        }
        return result;
    }


    public static void Inspect(string path, string folder) {
        if(new FileInfo(path).Length>32000000)throw new InvalidDataException("图片不能超过 32 MB。");
        var frames=Parse(Read(File.ReadAllBytes(path)));
        for(int i=0;i<6;i++) {
            var e=new PngBitmapEncoder();
            e.Frames.Add(BitmapFrame.Create(frames[i]));
            using(var file=File.Open(Path.Combine(folder,(i+1)+".png"),FileMode.CreateNew))e.Save(file);
        }
    }
}
