using System;
using System.IO;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Interop;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using System.Windows.Threading;
using System.Runtime.InteropServices;
using System.Diagnostics;
using Forms=System.Windows.Forms;

sealed class PetWindow : Window {
    readonly Image pet = new Image{Stretch=Stretch.Uniform,VerticalAlignment=VerticalAlignment.Bottom};
    [DllImport("user32.dll")] static extern int GetWindowLong(IntPtr hwnd,int n);
    [DllImport("user32.dll")] static extern int SetWindowLong(IntPtr hwnd,int n,int value);
    public PetWindow(){
        WindowStyle=WindowStyle.None;ResizeMode=ResizeMode.NoResize;AllowsTransparency=true;
        ShowActivated=false;ShowInTaskbar=false;Topmost=true;Background=Brushes.Transparent;
        Content=pet;pet.RenderTransformOrigin=new Point(.5,.5);
        RenderOptions.SetBitmapScalingMode(pet,BitmapScalingMode.HighQuality);
        Width=304;Height=212;
    }
    public void Transparent(bool pass) {
        var hwnd=new WindowInteropHelper(this).EnsureHandle();
        int style=GetWindowLong(hwnd,-20);
        SetWindowLong(hwnd,-20,pass?style|32:style&~32);
    }
    public void Draw(BitmapSource image,bool left=false) {
        pet.Source=image;
        if ((pet.RenderTransform is ScaleTransform)!=left)
            pet.RenderTransform=left?(Transform)new ScaleTransform(-1,1):Transform.Identity;
    }
    public Rect Box {get{return new Rect(Left,Top,Width,Height);}
        set{Width=value.Width;Height=value.Height;Left=value.Left;Top=value.Top;}}
}

sealed class Desktop {
    readonly PetWindow pet=new PetWindow();
    readonly PetWindow[] runners={new PetWindow()};
    readonly Forms.NotifyIcon tray=new Forms.NotifyIcon();
    readonly Forms.ContextMenuStrip menu=new Forms.ContextMenuStrip();
    readonly DispatcherTimer timer=new DispatcherTimer();
    readonly Stopwatch clock=Stopwatch.StartNew();
    readonly string folder;
    readonly Activity activity;
    public BitmapSource[] frames;
    double key=-10,mouse=-10,idle,last,sample;
    bool visible=true,enabled=true,pass,drag,dialog;
    Rect area;
    Point down,origin,track;
    Vector velocity;
    int side;
    Chase chase;
    Toss toss;
    double Now {get{return clock.Elapsed.TotalSeconds;}}
    string Config {get{return Path.Combine(folder,"options.txt");}}
    public Desktop(string dir,BitmapSource[] sprites){
        frames=sprites;
        folder=dir;Directory.CreateDirectory(dir);
        area=SystemParameters.WorkArea;
        Place(area.Right-318,area.Bottom-226,304);
        if(File.Exists(Config)) {
            int[] v=Array.ConvertAll(File.ReadAllLines(Config),s=>{int n;int.TryParse(s,out n);return n;});
            if(v.Length==5){
                Place(v[0],v[1],v[2]);enabled=v[3]!=0;pass=v[4]!=0;
            }
        }
        pet.Draw(Select(0,0));pet.Transparent(pass);
        foreach(var r in runners)r.Transparent(true);
        activity=new Activity(new WindowInteropHelper(pet).EnsureHandle(),Input);
        pet.MouseLeftButtonDown+=(s,e)=>{
            if(toss!=null)return;
            drag=true;pet.CaptureMouse();origin=pet.Box.TopLeft;
            down=track=Pointer();velocity=new Vector();sample=Now;
        };
        pet.MouseMove+=(s,e)=>{
            if(!drag)return;
            Point pos=Pointer();double t=Now;
            var next=origin+(pos-down);Place(next.X,next.Y,pet.Width);
            if(t-sample>.02){velocity=(pos-track)/(t-sample);sample=t;track=pos;}
        };
        pet.MouseLeftButtonUp+=(s,e)=>{
            if(!drag)return;
            drag=false;pet.ReleaseMouseCapture();
            if(velocity.Y< -460 && Now-sample<.10) toss=new Toss(area,pet.Box,velocity);
            idle=Now;Save();
        };
        pet.LostMouseCapture+=(s,e)=>{drag=false;};
        pet.MouseWheel+=(s,e)=>{if(!drag&&toss==null)Resize(pet.Width*Math.Pow(1.1,e.Delta/120.0),e.GetPosition(pet));};
        pet.MouseRightButtonUp+=(s,e)=>menu.Show(Forms.Cursor.Position);
        menu.Opening+=(s,e)=>{BuildMenu();e.Cancel=false;};
        BuildMenu();
        tray.Icon=System.Drawing.SystemIcons.Application;
        tray.Text="PawPair · 我的桌宠";tray.ContextMenuStrip=menu;
        tray.DoubleClick+=(s,e)=>Show(!visible);
        timer.Interval=TimeSpan.FromMilliseconds(16);timer.Tick+=(s,e)=>Tick(Now);
        tray.Visible=true;Show(true);
    }
    Point Pointer(){
        var pt=Forms.Cursor.Position;
        return PresentationSource.FromVisual(pet).CompositionTarget.TransformFromDevice.Transform(new Point(pt.X,pt.Y));
    }
    void Place(double x,double y,double w){
        w=Math.Min(544,Math.Max(96,w));double h=w*536/768;
        pet.Box=new Rect(Math.Max(area.Left,Math.Min(area.Right-w,x)),Math.Max(area.Top,Math.Min(area.Bottom-h,y)),w,h);
    }
    void Resize(double w,Point p){
        w=Math.Max(96,Math.Min(544,w));
        double delta=1-w/pet.Width;
        Place(pet.Left+p.X*delta,pet.Top+p.Y*delta,w);
        idle=Now;Save();
    }
    void Save(){
        File.WriteAllLines(Config,new[]{((int)pet.Left).ToString(),((int)pet.Top).ToString(),((int)pet.Width).ToString(),enabled?"1":"0",pass?"1":"0"});
    }
    void Add(string title,Action action,bool check=false){
        var item=new Forms.ToolStripMenuItem(title){Checked=check};
        item.Click+=delegate{
            try {Stop();idle=Now;dialog=true;action();Save();}
            catch(Exception ex){MessageBox.Show(ex.Message,"我的桌宠");}
            finally {dialog=false;idle=Now;}
        };
        menu.Items.Add(item);
    }
    void BuildMenu(){
        for(int j=menu.Items.Count-1;j>=0;j--)menu.Items[j].Dispose();menu.Items.Clear();
        Add("空闲时跑酷",()=>enabled=!enabled,enabled);
        Add("鼠标穿透",()=>{pass=!pass;pet.Transparent(pass);},pass);
        Add(visible?"隐藏桌宠":"显示桌宠",()=>Show(!visible));
        Add("回到右下角",()=>{Place(area.Right-pet.Width-10,area.Bottom-pet.Height-6,pet.Width);Show(true);});
        foreach(int width in new[]{160,224,304,416,544}) {
            int size=width;
            Add("宽度 "+size,()=>Resize(size,new Point(pet.Width/2,pet.Height)),(int)pet.Width==size);
        }
        Add("退出我的桌宠",()=>Application.Current.Shutdown());
    }
    void Show(bool show){
        Stop();visible=show;idle=last=Now;key=mouse=-10;
        activity.Listen(visible);
        if(visible){pet.Draw(Select(0,0));pet.Show();timer.Start();}
        else {timer.Stop();pet.Hide();}
    }
    public void Dispose(){
        timer.Stop();tray.Visible=false;tray.Dispose();menu.Dispose();
        pet.Close();foreach(var r in runners)r.Close();
    }
    void Stop(){
        toss=null;chase=null;
        foreach(var r in runners)r.Hide();
        pet.Opacity=1;pet.Transparent(pass);
    }
    public void Input(bool keyboard){
        if(!visible||dialog)return;
        idle=Now;
        if(keyboard){key=idle;side=1-side;}else mouse=idle;
        if(chase!=null)chase.Return(idle);
    }
    public BitmapSource Select(int c,int m) {
        return frames[c>0?c:m>0?3:0];
    }
    public void Tick(double now) {
        double dt=now-last;last=now;
        if(!visible||drag||dialog||menu.Visible)return;
        if(area!=SystemParameters.WorkArea){
            Stop();area=SystemParameters.WorkArea;Place(pet.Left,pet.Top,pet.Width);idle=now;
        }
        if(toss!=null){
            bool flying=toss.Advance(dt);
            pet.Left=toss.Pos.X;pet.Top=toss.Pos.Y;
            pet.Draw(frames[0]);
            if(flying)return;
            toss=null;Save();idle=now;
        }
        if(chase==null&&enabled&&now-idle>=6){
            chase=new Chase(area,pet.Box,now);pet.Opacity=0;pet.Transparent(true);
        }
        if(chase!=null){
            if(chase.Update(now)){
                for(int i=0;i<1;i++){
                    var a=chase.Actors[i];var r=runners[i];
                    var src=frames[a.Frame>=9?0:4+(a.Frame/4)%2];
                    r.Draw(src,a.Left && a.Frame<9);
                    r.Box=new Rect(a.Pos.X-chase.W/2,a.Pos.Y-chase.H/2,chase.W,chase.H);
                    if(!r.IsVisible)r.Show();
                }
                return;
            }
            Stop();idle=now;
        }
        int c=now-key<1.35?1+side:0,m=now-mouse<1.1?1+((int)(now*4)%2):0;
        if(mouse>key)c=0;
        pet.Draw(Select(c,m));
    }
    public bool Running {get{return chase!=null;}}
}
