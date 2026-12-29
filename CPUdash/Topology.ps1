# Lists the cores of the CPU for CPUdash, one line per core: efficiency class;numbers of its threads, e.g. "1;0,1".
# A higher class is a faster core (P-core). CPUdash runs this once and saves the result in Cores.txt.
Add-Type @'
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
public static class Topology {
    [DllImport("kernel32.dll", SetLastError = true)] static extern bool GetLogicalProcessorInformationEx(int relation, IntPtr buffer, ref int length);
    [DllImport("kernel32.dll")] static extern int GetActiveProcessorCount(ushort group);
    public static List<string> Cores() {
        var result = new List<string>();
        int length = 0;
        GetLogicalProcessorInformationEx(0, IntPtr.Zero, ref length);
        IntPtr buffer = Marshal.AllocHGlobal(length);
        if (!GetLogicalProcessorInformationEx(0, buffer, ref length)) return result;
        // SYSTEM_LOGICAL_PROCESSOR_INFORMATION_EX: size at 4, efficiency class at 9, affinity mask at 32, processor group behind it
        for (int offset = 0; offset < length; offset += Marshal.ReadInt32(buffer, offset + 4)) {
            long mask = Marshal.ReadIntPtr(buffer, offset + 32).ToInt64();
            int group = Marshal.ReadInt16(buffer, offset + 32 + IntPtr.Size), first = 0;
            for (ushort i = 0; i < group; i++) first += GetActiveProcessorCount(i);
            var threads = new List<string>();
            for (int bit = 0; bit < IntPtr.Size * 8; bit++) if ((mask >> bit & 1) == 1) threads.Add((first + bit).ToString());
            result.Add(Marshal.ReadByte(buffer, offset + 9) + ";" + string.Join(",", threads.ToArray()));
        }
        Marshal.FreeHGlobal(buffer);
        return result;
    }
}
'@
[Topology]::Cores()
