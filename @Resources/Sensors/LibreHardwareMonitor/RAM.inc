;RAMdash - sensor measures for SensorSource=LibreHardwareMonitor.
;Sensor IDs are set in Variables.inc. The measures start disabled, Guard.inc enables them.
;Every LibreMeter measure has to be listed in Sensors= below, otherwise it stays disabled.

[Variables]
@IncludeGuard=#@#Sensors\LibreHardwareMonitor\Guard.inc

[MeasureLHMGuard]
Sensors=measureDIMM1Temp|measureDIMM2Temp

[measureDIMM1Temp]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-DIMM1-Temp#
Disabled=1

[measureDIMM2Temp]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-DIMM2-Temp#
Disabled=1

[measureRAMTemp]
Measure=Calc
Formula=Max(measureDIMM1Temp, measureDIMM2Temp)
