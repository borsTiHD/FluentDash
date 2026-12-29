# Lists the batteries of all wireless devices for BATTERYdash, one line per device:
#   source;kind;name;percent;state;hours     e.g. "ghub;HEADSET;PRO X 2 LIGHTSPEED;68;;34"
# state: empty, "charging", "full" (still plugged in) or "off" (known, but switched off or asleep).
# percent is empty if it is not known. The Xbox controller only knows the steps E, L, M and F (empty, low, medium, full).
# The last line of G HUB is "ghub;ok" or "ghub;error", so that the skin can tell a removed device from a missing program.
$ErrorActionPreference = 'Stop'

Add-Type @'
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Runtime.InteropServices;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using Microsoft.Win32.SafeHandles;
public static class Controllers {
    [DllImport("cfgmgr32.dll", CharSet = CharSet.Unicode)] static extern int CM_Get_Device_Interface_List_SizeW(out int length, ref Guid type, string device, int flags);
    [DllImport("cfgmgr32.dll", CharSet = CharSet.Unicode)] static extern int CM_Get_Device_Interface_ListW(ref Guid type, string device, char[] buffer, int length, int flags);
    [DllImport("kernel32.dll", CharSet = CharSet.Unicode)] static extern SafeFileHandle CreateFileW(string path, uint access, int share, IntPtr security, int mode, int flags, IntPtr template);
    [DllImport("xinput1_4.dll")] static extern int XInputGetBatteryInformation(int user, byte device, byte[] info);

    // The Steam Controller sends its battery every 3.5 seconds, it cannot be asked for it. The format is the one of SDL
    // (TritonBatteryStatus_t): report 0x43, state (1 discharging, 2 charging, 4 full), percent. Steam may run at the same time.
    const int Wait = 4500, Silence = 1500;

    static string Steam(string path, bool puck) {
        using (var handle = CreateFileW(path, 0x80000000, 3, IntPtr.Zero, 3, 0x40000000, IntPtr.Zero)) {
            // Windows keeps the mouse and keyboard of the controller for itself
            if (handle.IsInvalid) return null;
            try {
                using (var stream = new FileStream(handle, FileAccess.Read, 64, true)) {
                    var buffer = new byte[64];
                    var time = Stopwatch.StartNew();
                    while (time.ElapsedMilliseconds < Wait) {
                        // The puck has four places. A place without a controller is silent, a controller sends all the time.
                        long left = Wait - time.ElapsedMilliseconds;
                        var read = stream.ReadAsync(buffer, 0, buffer.Length);
                        if (!read.Wait((int)Math.Max(1, puck ? Math.Min(left, Silence) : left))) return null;
                        if (read.Result < 3 || buffer[0] != 0x43) continue;
                        string state = buffer[1] == 2 ? "charging" : buffer[1] == 4 ? "full" : "";
                        return "steam;CONTROLLER;Steam Controller;" + Math.Min((int)buffer[2], 100) + ";" + state + ";";
                    }
                }
            } catch (Exception) { }
            return null;
        }
    }

    public static Task<string>[] StartSteam() {
        var type = new Guid("4d1e55b2-f16f-11cf-88cb-001111000030");
        var tasks = new List<Task<string>>();
        int length;
        if (CM_Get_Device_Interface_List_SizeW(out length, ref type, null, 0) != 0) return tasks.ToArray();
        var list = new char[length];
        if (CM_Get_Device_Interface_ListW(ref type, null, list, length, 0) != 0) return tasks.ToArray();
        foreach (var item in new string(list).Split('\0')) {
            string path = item, name = item.ToLowerInvariant();
            // 1302 cable, 1303 Bluetooth, 1304 and 1305 puck
            bool puck = Regex.IsMatch(name, "28de.pid[_&]130[45]"), direct = Regex.IsMatch(name, "28de.pid[_&]130[23]");
            if (puck || direct) tasks.Add(Task.Factory.StartNew(() => Steam(path, puck), TaskCreationOptions.LongRunning));
        }
        return tasks.ToArray();
    }

    // Type 2 and 3 are batteries, everything else is a cable or a controller made up by a program
    public static List<string> Xbox() {
        var result = new List<string>();
        for (int user = 0; user < 4; user++) {
            var info = new byte[2];
            if (XInputGetBatteryInformation(user, 0, info) == 0 && (info[0] == 2 || info[0] == 3) && info[1] < 4)
                result.Add("xbox;CONTROLLER;Xbox Controller;" + "ELMF"[info[1]] + ";;");
        }
        return result;
    }
}
'@

# Logitech G HUB answers on a local WebSocket. It is not documented, G HUB uses it for its own window.
function Get-Logitech {
    $socket = New-Object System.Net.WebSockets.ClientWebSocket
    $token = (New-Object System.Threading.CancellationTokenSource 5000).Token
    $buffer = New-Object 'ArraySegment[byte]' (, (New-Object byte[] 65536))

    function Get-Answer($path) {
        $question = [Text.Encoding]::UTF8.GetBytes((@{ msgId = $path; verb = 'GET'; path = $path } | ConvertTo-Json -Compress))
        [void]$socket.SendAsync((New-Object 'ArraySegment[byte]' (, $question)), 'Text', $true, $token).GetAwaiter().GetResult()
        # G HUB sends other messages in between
        do {
            $data = New-Object System.IO.MemoryStream
            do {
                $part = $socket.ReceiveAsync($buffer, $token).GetAwaiter().GetResult()
                if ($part.MessageType -eq 'Close') { throw 'G HUB closed the connection' }
                $data.Write($buffer.Array, 0, $part.Count)
            } until ($part.EndOfMessage)
            $answer = [Text.Encoding]::UTF8.GetString($data.ToArray()) | ConvertFrom-Json
        } until ($answer.msgId -eq $path)
        $answer
    }

    try {
        $socket.Options.AddSubProtocol('json')
        $socket.Options.SetRequestHeader('Origin', 'file://')
        [void]$socket.ConnectAsync([Uri]'ws://127.0.0.1:9010', $token).GetAwaiter().GetResult()
        foreach ($device in (Get-Answer '/devices/list').payload.deviceInfos) {
            if (-not $device.capabilities.hasBatteryStatus) { continue }
            $answer = Get-Answer "/battery/$($device.id)/state"
            $battery = $answer.payload
            $known = $answer.result.code -eq 'SUCCESS' -and $null -ne $battery.percentage
            $state = if ($device.state -ne 'ACTIVE' -or -not $known) { 'off' } elseif ($battery.fullyCharged) { 'full' } elseif ($battery.charging) { 'charging' } else { '' }
            $percent = if ($known) { [math]::Round($battery.percentage) } else { '' }
            $hours = if ($known -and $battery.mileage -gt 0) { [math]::Round($battery.mileage) } else { '' }
            $name = $device.displayName -replace '[^ -~]|;', ''
            "ghub;$($device.deviceType);$name;$percent;$state;$hours"
        }
        'ghub;ok'
    } catch { 'ghub;error' } finally { $socket.Dispose() }
}

$steam = [Controllers]::StartSteam()
Get-Logitech
foreach ($task in $steam) { if ($task.Result) { $task.Result } }
[Controllers]::Xbox()
