using System;
using System.Runtime.InteropServices;
using System.Windows.Interop;

// Inspect only the raw input header's device type. Never copy the key or mouse payload.
sealed class Activity {
    [StructLayout(LayoutKind.Sequential)]
    struct Device {
        public ushort Page, Usage;
        public uint Flags;
        public IntPtr Target;
    }
    [StructLayout(LayoutKind.Sequential)]
    struct Header {
        public uint Type, Size;
        public IntPtr Device, Param;
    }
    [DllImport("user32.dll",SetLastError=true)]
    static extern bool RegisterRawInputDevices(Device[] devices,uint count,uint size);
    [DllImport("user32.dll")]
    static extern uint GetRawInputData(IntPtr input,uint command,out Header data,ref uint bytes,uint headerSize);
    readonly IntPtr hwnd;
    readonly Action<bool> changed;
    readonly uint header=(uint)Marshal.SizeOf(typeof(Header));
    public Activity(IntPtr window,Action<bool> handler){
        hwnd=window;changed=handler;
        HwndSource.FromHwnd(window).AddHook(Message);
    }
    public void Listen(bool on) {
        var list=new Device[2];
        for(int i=0;i<2;i++) list[i]=new Device{Page=1,Usage=(ushort)(i==0?2:6),Flags=on?0x100u:1u,Target=on?hwnd:IntPtr.Zero};
        if(!RegisterRawInputDevices(list,2,(uint)Marshal.SizeOf(typeof(Device))))
            throw new System.ComponentModel.Win32Exception();
    }
    IntPtr Message(IntPtr window,int message,IntPtr w,IntPtr l,ref bool handled) {
        if(message==0xff) {
            uint size=header;
            Header h;
            if(GetRawInputData(l,0x10000005,out h,ref size,header)==header && h.Type<=1)
                changed(h.Type==1);
        }
        return IntPtr.Zero;
    }
}
