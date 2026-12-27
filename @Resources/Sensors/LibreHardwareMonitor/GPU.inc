;GPUdash - sensor measures for SensorSource=LibreHardwareMonitor.
;Sensor IDs are set in Variables.inc. The measures start disabled, Guard.inc enables them.
;Every LibreMeter measure has to be listed in Sensors= below, otherwise it stays disabled.

[Variables]
@IncludeGuard=#@#Sensors\LibreHardwareMonitor\Guard.inc

[MeasureLHMGuard]
Sensors=measureGPUusage|measureGPUpower|measureGPUVRAMusage|measureGPUfanSpeed|measureGPUTemp|measureGPUcoreClock|measureGPUmemoryClock|measureGPUHotSpotTemp|measureGPUVRAMTemp|measureGPU3D|measureGPUVideo|measureGPUMemCtrl|measureGPUfanRPM|measureGPUvoltage

[measureGPUusage]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-GPU0-Usage#
Disabled=1

[measureGPUpower]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-GPU0-Power#
Disabled=1

[measureGPUVRAMusage]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-GPU0-VRAMUsage#
Disabled=1

[measureGPUfanSpeed]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-GPU0-Fan0#
Disabled=1

[measureGPUTemp]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-GPU0-Temp#
Disabled=1

[measureGPUcoreClock]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-GPU0-CoreClock#
Disabled=1

[measureGPUmemoryClock]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-GPU0-VRAMClock#
Disabled=1

[measureGPUHotSpotTemp]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-GPU0-HotSpotTemp#
Disabled=1

[measureGPUVRAMTemp]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-GPU0-VRAMTemp#
Disabled=1

[measureGPU3D]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-GPU0-3D#
Disabled=1

[measureGPUVideo]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-GPU0-Video#
Disabled=1

[measureGPUMemCtrl]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-GPU0-MemCtrl#
Disabled=1

[measureGPUfanRPM]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-GPU0-Fan0RPM#
Disabled=1

[measureGPUvoltage]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-GPU0-Voltage#
Disabled=1
