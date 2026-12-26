using System;
using System.Windows;

struct Runner {
    public Point Pos;
    public int Frame;
    public bool Left;
}

class Chase {
    public Rect Area,Home;
    public double W,H;
    public Runner[] Actors=new Runner[1];
    public Runner[] Interrupted;
    public double Start,Pause;
    public Chase(Rect area,Rect home,double t) {

        Area=area;Home=home;Start=t;
        W=Math.Floor(Math.Min(home.Width*.79,Math.Min(area.Width*.32,area.Height*.44)));
        H=Math.Floor(W*460/660);
    }
    static double Clamp(double x) {return Math.Min(1,Math.Max(0,x));}
    static double Ease(double x) {x=Clamp(x);return x*x*(3-2*x);}
    Point Goal(int i) {
        return new Point(Math.Max(Area.Left+W/2,Math.Min(Area.Right-W/2,Home.Left+Home.Width*.5)),
            Math.Max(Area.Top+H/2,Math.Min(Area.Bottom-H/2,Home.Bottom-H*(i==0?.51:.91))));
    }
    public void Return(double now) {
        if(Interrupted!=null)return;
        Pause=now;
        Interrupted=(Runner[])Actors.Clone();
    }
    public bool Update(double now) {
        double t=now-Start;
        if(Interrupted!=null) {
            double elapsed=now-Pause;
            if(elapsed>=.96)return false;
            for(int i=0;i<1;i++){
                var b=Goal(i);
                var a=Interrupted[i];
                double beat=elapsed-i*.033;
                double f=Clamp((beat-.43)/(.53-.033*i));
                double u=.42*f+.58*Ease(f);
                Actors[i].Pos=a.Pos+(b-a.Pos)*u;
                Actors[i].Pos.Y-=Math.Sin(Math.PI*f)*H*(i==0?.12:.3);
                if(beat<.43) Actors[i].Pos.Y-=Math.Sin(Math.PI*Clamp(beat/.18))*H*.07;
                Actors[i].Left=beat<.43?a.Left:b.X<a.Pos.X;
                Actors[i].Frame=beat<.11?10:beat<.43?11:f>.95?9:(int)(beat*40)%8;
            }
            return true;
        }
        if(t>=11.8)return false;
        bool flip=Home.Left+Home.Width/2<Area.Left+Area.Width/2;
        var area=Area;
        area.Inflate(-W/2-3,-H*1.04);
        double[] xs={0,0,.98,.03,.94,.15,0},ys={0,.81,.23,.12,.78,.6,0};
        for(int i=0;i<1;i++){
            double f=6*Clamp((t-.21)/11);
            int j=Math.Min(5,(int)f);
            f-=j;
            var route=new Point[7];
            route[0]=route[6]=Goal(i);
            for(int k=1;k<6;k++) route[k]=new Point(area.Left+area.Width*(flip?1-xs[k]:xs[k]),area.Top+area.Height*ys[k]);
            var a=route[j];var b=route[j+1];
            double u=.5-.5*Math.Cos(Math.PI*f);
            double m0=j==0?0:(b.Y-route[j-1].Y)*.55;
            double m1=j==5?0:(route[j+2].Y-a.Y)*.55;
            double phase=Math.Min(7,Math.Max(2,Math.Round((b-a).Length/(W*1.25))))*(.38*f+.62*u);
            Actors[i].Pos=new Point(a.X+(b.X-a.X)*u,a.Y+(b.Y-a.Y)*Ease(f)+f*(1-f)*((1-f)*m0-f*m1)-H*.033*(1-Math.Cos(phase*2*Math.PI)));
            Actors[i].Left=b.X<a.X;
            Actors[i].Frame=(f==0||f==1)?9:Math.Min(f,1-f)<.063?8:(int)(phase*8+6)%8;
        }
        return true;
    }
}

class Toss {
    public Point Pos;
    Rect limits;
    Vector speed;
    int landings;
    double rest;
    public bool Landed {get{return landings!=0;}}
    public Toss(Rect area,Rect box,Vector velocity) {
        limits=new Rect(area.X,area.Y,Math.Max(0,area.Width-box.Width),Math.Max(0,area.Height-box.Height));
        Pos=box.TopLeft;
        speed=new Vector(Math.Max(-720,Math.Min(720,velocity.X*.45)),Math.Max(-1520,velocity.Y*.68));
    }
    public bool Advance(double dt) {
        for(double left=Math.Min(.1,dt);left>0;) {
            double step=Math.Min(left,1.0/240);left-=step;
            if(landings>=2){rest+=step;continue;}
            speed.Y+=step*2800;
            Pos+=speed*step;
            if(Pos.X<limits.Left || Pos.X>limits.Right){
                Pos.X=Math.Max(limits.Left,Math.Min(limits.Right,Pos.X));speed.X*=-.38;
            }
            if(Pos.Y<limits.Top){Pos.Y=limits.Top;speed.Y=Math.Abs(speed.Y)*.12;}
            if(Pos.Y>=limits.Bottom){
                Pos.Y=limits.Bottom;speed.X*=.32;
                speed.Y=++landings==1?-Math.Abs(speed.Y)*.22:0;
            }
        }
        return rest<.42;
    }
}
