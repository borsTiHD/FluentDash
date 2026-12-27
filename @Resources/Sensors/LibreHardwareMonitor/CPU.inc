;CPUdash - sensor measures for SensorSource=LibreHardwareMonitor.
;Sensor IDs are set in Variables.inc. The measures start disabled, Guard.inc enables them.
;Every LibreMeter measure has to be listed in Sensors= below, otherwise it stays disabled.

[Variables]
@IncludeGuard=#@#Sensors\LibreHardwareMonitor\Guard.inc

[MeasureLHMGuard]
Sensors=measureCPUPowerUsage|measureCPUVoltage|measureCPU0speed|measureCPU1speed|measureCPU2speed|measureCPU3speed|measureCPU4speed|measureCPU5speed|measureCPU6speed|measureCPU7speed|measureCPU0Temp|measureCPU1Temp|measureCPU2Temp|measureCPU3Temp|measureCPU4Temp|measureCPU5Temp|measureCPU6Temp|measureCPU7Temp|measurePUMPfan|measureSYS1fan

[measureCPUPowerUsage]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-CPU-PowerUsage#
Disabled=1

[measureCPUVoltage]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-CPU-Voltage#
Disabled=1

[measureCPU0speed]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-CPU-Core0Clock#
Disabled=1

[measureCPU1speed]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-CPU-Core1Clock#
Disabled=1

[measureCPU2speed]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-CPU-Core2Clock#
Disabled=1

[measureCPU3speed]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-CPU-Core3Clock#
Disabled=1

[measureCPU4speed]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-CPU-Core4Clock#
Disabled=1

[measureCPU5speed]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-CPU-Core5Clock#
Disabled=1

[measureCPU6speed]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-CPU-Core6Clock#
Disabled=1

[measureCPU7speed]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-CPU-Core7Clock#
Disabled=1

[measureCPU0Temp]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-CPU-Core0Temp#
Disabled=1

[measureCPU1Temp]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-CPU-Core1Temp#
Disabled=1

[measureCPU2Temp]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-CPU-Core2Temp#
Disabled=1

[measureCPU3Temp]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-CPU-Core3Temp#
Disabled=1

[measureCPU4Temp]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-CPU-Core4Temp#
Disabled=1

[measureCPU5Temp]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-CPU-Core5Temp#
Disabled=1

[measureCPU6Temp]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-CPU-Core6Temp#
Disabled=1

[measureCPU7Temp]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-CPU-Core7Temp#
Disabled=1

[measurePUMPfan]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-MOBO-PUMP-Fan#
Disabled=1

[measureSYS1fan]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-MOBO-SYS1-Fan#
Disabled=1
