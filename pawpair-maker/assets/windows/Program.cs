using System;
using System.IO;
using System.Reflection;
using System.Threading;
using System.Windows;

static class Program {
    [STAThread] static int Main(){
        try{
            string id=Assembly.GetExecutingAssembly().ManifestModule.ModuleVersionId.ToString("N");
            string folder=Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),"PawPair",id);
            bool created;
            using(var mutex=new Mutex(true,"Local\\PawPair-"+id,out created)){
                if(!created)return 0;
                var app=new Application{ShutdownMode=ShutdownMode.OnExplicitShutdown};
                using(var stream=Assembly.GetExecutingAssembly().GetManifestResourceStream("Pet"))
                using(var bytes=new MemoryStream()){
                    stream.CopyTo(bytes);
                    var desk=new Desktop(folder,Sheet.Parse(Sheet.Read(bytes.ToArray())));
                    app.Exit+=delegate{desk.Dispose();};
                    return app.Run();
                }
            }
        }catch(Exception ex){
            MessageBox.Show(ex.Message,"我的桌宠");
            return 1;
        }
    }
}
