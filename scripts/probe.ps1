# Print the screen origin of the app's WebView2 surface plus the window frame.
# Usage: .\scripts\probe.ps1 [-ProcessId 123]
param([int]$ProcessId = 0, [string]$ProcessName = "NOVA.App")

Add-Type @"
using System;
using System.Text;
using System.Collections.Generic;
using System.Runtime.InteropServices;
public class Probe {
    public delegate bool EnumProc(IntPtr h, IntPtr p);
    [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
    [DllImport("user32.dll")] public static extern bool EnumChildWindows(IntPtr parent, EnumProc cb, IntPtr p);
    [DllImport("user32.dll")] public static extern int GetClassName(IntPtr h, StringBuilder s, int max);
    [DllImport("user32.dll")] public static extern bool ClientToScreen(IntPtr h, ref POINT p);
    [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
    [DllImport("dwmapi.dll")] public static extern int DwmGetWindowAttribute(IntPtr h, int attr, out RECT r, int size);
    public struct POINT { public int X, Y; }
    public struct RECT { public int Left, Top, Right, Bottom; }

    public static List<string> Walk(IntPtr root) {
        var found = new List<string>();
        EnumChildWindows(root, (h, p) => {
            var sb = new StringBuilder(256);
            GetClassName(h, sb, 256);
            var pt = new POINT();
            ClientToScreen(h, ref pt);
            found.Add(sb.ToString() + "|" + pt.X + "," + pt.Y);
            return true;
        }, IntPtr.Zero);
        return found;
    }
}
"@

[Probe]::SetProcessDPIAware() | Out-Null
$p = if ($ProcessId -gt 0) { Get-Process -Id $ProcessId } else { Get-Process $ProcessName | Select-Object -First 1 }
$h = $p.MainWindowHandle

$dwm = New-Object Probe+RECT
if ([Probe]::DwmGetWindowAttribute($h, 9, [ref]$dwm, 16) -ne 0) { [Probe]::GetWindowRect($h, [ref]$dwm) | Out-Null }
"frame: $($dwm.Left),$($dwm.Top)  size $($dwm.Right - $dwm.Left)x$($dwm.Bottom - $dwm.Top)"
[Probe]::Walk($h) | ForEach-Object { "child: $_" }
