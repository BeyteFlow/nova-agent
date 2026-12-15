# Records the demo clip from the running app window. Window must be at its default
# size/position: the beats below use fixed window-relative coordinates.
param(
    [string]$Out = "docs/media/nova-demo.mp4",
    [int]$Seconds = 34
)

$ErrorActionPreference = "Stop"
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class Rec {
    [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int cx, int cy, uint flags);
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int c);
    [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);
    [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
    [DllImport("user32.dll")] public static extern void mouse_event(uint f, int dx, int dy, int d, IntPtr e);
    [DllImport("dwmapi.dll")] public static extern int DwmGetWindowAttribute(IntPtr h, int attr, out RECT r, int size);
    public struct RECT { public int Left, Top, Right, Bottom; }
}
"@
[Rec]::SetProcessDPIAware() | Out-Null
Add-Type -AssemblyName System.Windows.Forms

$p = Get-Process NOVA.App | Select-Object -First 1
$h = $p.MainWindowHandle
if ($h -eq [IntPtr]::Zero) { throw "app window not found" }
if ([Rec]::IsIconic($h)) { [Rec]::ShowWindow($h, 9) | Out-Null }

$r = New-Object Rec+RECT
[Rec]::DwmGetWindowAttribute($h, 9, [ref]$r, 16) | Out-Null
$w = $r.Right - $r.Left
$hh = $r.Bottom - $r.Top

function Tap([int]$x, [int]$y) {
    [Rec]::SetCursorPos($r.Left + $x, $r.Top + $y) | Out-Null
    [Rec]::mouse_event(0x0002, 0, 0, 0, [IntPtr]::Zero)
    [Rec]::mouse_event(0x0004, 0, 0, 0, [IntPtr]::Zero)
}

function Wheel([int]$notches) {
    for ($i = 0; $i -lt [Math]::Abs($notches); $i++) {
        $d = if ($notches -lt 0) { 120 } else { -120 }
        [Rec]::mouse_event(0x0800, 0, 0, $d, [IntPtr]::Zero)
        Start-Sleep -Milliseconds 90
    }
}

[Rec]::SetWindowPos($h, [IntPtr](-1), 0, 0, 0, 0, 0x0003) | Out-Null
Start-Sleep -Milliseconds 800

$root = Split-Path $PSScriptRoot -Parent
$out = Join-Path $root $Out
# Crop the 1px DWM border so the clip matches the screenshots. x264 needs even dims.
$cw = $w - 2; if ($cw % 2) { $cw-- }
$ch = $hh - 2; if ($ch % 2) { $ch-- }
$crop = "crop=$($cw):$($ch):1:1"
$ffmpeg = (Get-Command ffmpeg -ErrorAction SilentlyContinue).Source
if (-not $ffmpeg) { $ffmpeg = "C:\Python314\Scripts\ffmpeg.exe" }
if (-not (Test-Path $ffmpeg)) { throw "ffmpeg not found" }
# Be on an empty chat page before the clip starts, not on the last page visited.
Tap 169 201            # New conversation; first tap can be swallowed by activation
Start-Sleep -Milliseconds 350
Tap 169 201
Start-Sleep -Seconds 2

$ff = Start-Process -PassThru -NoNewWindow $ffmpeg -ArgumentList @(
    "-y", "-f", "gdigrab", "-framerate", "30", "-draw_mouse", "0",
    "-offset_x", "$($r.Left)", "-offset_y", "$($r.Top)", "-video_size", "$($w)x$($hh)",
    "-i", "desktop", "-t", "$Seconds", "-vf", $crop,
    "-c:v", "libx264", "-preset", "medium", "-crf", "23", "-pix_fmt", "yuv420p",
    "-movflags", "+faststart", $out
)

Start-Sleep -Seconds 1
Tap 900 850            # composer
Start-Sleep -Milliseconds 400
[System.Windows.Forms.SendKeys]::SendWait("Add up 128, 99 and 47, then tell me the time.")
Start-Sleep -Milliseconds 600
[System.Windows.Forms.SendKeys]::SendWait("{ENTER}")

Start-Sleep -Seconds 24   # streaming answer, two tool calls; never navigate mid-stream
Tap 109 606               # Documents
Start-Sleep -Seconds 2
Tap 845 361               # search box
Start-Sleep -Milliseconds 400
[System.Windows.Forms.SendKeys]::SendWait("privacy review")
Start-Sleep -Milliseconds 400
Tap 1338 361              # Search
Start-Sleep -Seconds 3
Tap 109 762               # Privacy
Start-Sleep -Seconds 2
Tap 900 500               # focus the page so the wheel/keys reach it
Wheel 7                   # scroll down to the activity log
Start-Sleep -Seconds 2
Tap 109 658               # Memory
Start-Sleep -Seconds 3

if (-not $ff.HasExited) { Wait-Process -Id $ff.Id }
[Rec]::SetWindowPos($h, [IntPtr](-2), 0, 0, 0, 0, 0x0003) | Out-Null
"saved $out"
