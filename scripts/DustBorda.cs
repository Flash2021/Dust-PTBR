// DustBorda: troca a tela cheia exclusiva do XNA (que fica branca em PCs novos)
// por "tela cheia sem borda" (janela sem moldura do tamanho do monitor).
using System;
using System.Reflection;
using System.Runtime.InteropServices;
using Microsoft.Xna.Framework;

public static class DustBorda
{
    [DllImport("user32.dll")] static extern int GetWindowLong(IntPtr h, int i);
    [DllImport("user32.dll")] static extern int SetWindowLong(IntPtr h, int i, int v);
    [DllImport("user32.dll")] static extern bool SetWindowPos(IntPtr h, IntPtr a, int x, int y, int w, int ht, uint f);
    [DllImport("user32.dll")] static extern IntPtr MonitorFromWindow(IntPtr h, uint f);
    [DllImport("user32.dll")] static extern bool GetMonitorInfo(IntPtr m, ref MONITORINFO mi);
    [StructLayout(LayoutKind.Sequential)] struct RECT { public int L, T, R, B; }
    [StructLayout(LayoutKind.Sequential)] struct MONITORINFO { public int cbSize; public RECT rcMonitor; public RECT rcWork; public int dwFlags; }

    const int GWL_STYLE = -16;
    const int BORDAS = 0x00CF0000; // caption, borda, sysmenu, min/max, thickframe
    static bool cheia;
    static int estiloOriginal;

    static IntPtr Janela(GraphicsDeviceManager g)
    {
        foreach (var f in typeof(GraphicsDeviceManager).GetFields(BindingFlags.Instance | BindingFlags.NonPublic))
            if (typeof(Game).IsAssignableFrom(f.FieldType))
            {
                var game = f.GetValue(g) as Game;
                if (game != null && game.Window != null) return game.Window.Handle;
            }
        return System.Diagnostics.Process.GetCurrentProcess().MainWindowHandle;
    }

    public static bool EstaCheia(GraphicsDeviceManager g) { return cheia; }

    public static void Alternar(GraphicsDeviceManager g)
    {
        cheia = !cheia;
        Ajustar(g);
    }

    public static void Aplicar(GraphicsDeviceManager g)
    {
        if (g.IsFullScreen) g.IsFullScreen = false; // nunca usar a exclusiva
        g.ApplyChanges();
        Ajustar(g);
    }

    static void Ajustar(GraphicsDeviceManager g)
    {
        IntPtr h = Janela(g);
        if (h == IntPtr.Zero) return;
        int st = GetWindowLong(h, GWL_STYLE);
        if (cheia)
        {
            if ((st & BORDAS) != 0) estiloOriginal = st;
            SetWindowLong(h, GWL_STYLE, st & ~BORDAS);
            var mi = new MONITORINFO(); mi.cbSize = Marshal.SizeOf(typeof(MONITORINFO));
            GetMonitorInfo(MonitorFromWindow(h, 2), ref mi);
            SetWindowPos(h, IntPtr.Zero, mi.rcMonitor.L, mi.rcMonitor.T,
                mi.rcMonitor.R - mi.rcMonitor.L, mi.rcMonitor.B - mi.rcMonitor.T, 0x0020 | 0x0040);
        }
        else if ((st & BORDAS) == 0 && estiloOriginal != 0)
        {
            SetWindowLong(h, GWL_STYLE, estiloOriginal);
            int w = g.PreferredBackBufferWidth, ht = g.PreferredBackBufferHeight;
            SetWindowPos(h, IntPtr.Zero, 0, 0, w, ht, 0x0020 | 0x0040);
        }
    }
}
