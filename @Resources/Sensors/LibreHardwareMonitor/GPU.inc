;GPUdash - sensor measures for SensorSource=LibreHardwareMonitor.
;Sensor IDs are set in Variables.inc. Sensors.lua writes the values into the measures (Formula).
;Every measure has to be listed in Sensors= below, otherwise its value stays 0.

[Variables]
;-- Read the sensors every n updates of the skin --
SensorRate=1
@IncludeLHM=#@#Sensors\LibreHardwareMonitor\Sensors.inc

[measureLHMSensors]
Sensors=measureGPUusage|measureGPUpower|measureGPUVRAMusage|measureGPUfanSpeed|measureGPUTemp|measureGPUcoreClock|measureGPUmemoryClock|measureGPUHotSpotTemp|measureGPUVRAMTemp|measureGPU3D|measureGPUVideo|measureGPUMemCtrl|measureGPUfanRPM|measureGPUvoltage

[measureGPUusage]
Measure=Calc
Formula=0
SensorId=#LHM-GPU0-Usage#

[measureGPUpower]
Measure=Calc
Formula=0
SensorId=#LHM-GPU0-Power#

[measureGPUVRAMusage]
Measure=Calc
Formula=0
SensorId=#LHM-GPU0-VRAMUsage#

[measureGPUfanSpeed]
Measure=Calc
Formula=0
SensorId=#LHM-GPU0-Fan0#

[measureGPUTemp]
Measure=Calc
Formula=0
SensorId=#LHM-GPU0-Temp#

[measureGPUcoreClock]
Measure=Calc
Formula=0
SensorId=#LHM-GPU0-CoreClock#

[measureGPUmemoryClock]
Measure=Calc
Formula=0
SensorId=#LHM-GPU0-VRAMClock#

[measureGPUHotSpotTemp]
Measure=Calc
Formula=0
SensorId=#LHM-GPU0-HotSpotTemp#

[measureGPUVRAMTemp]
Measure=Calc
Formula=0
SensorId=#LHM-GPU0-VRAMTemp#

[measureGPU3D]
Measure=Calc
Formula=0
SensorId=#LHM-GPU0-3D#

[measureGPUVideo]
Measure=Calc
Formula=0
SensorId=#LHM-GPU0-Video#

[measureGPUMemCtrl]
Measure=Calc
Formula=0
SensorId=#LHM-GPU0-MemCtrl#

[measureGPUfanRPM]
Measure=Calc
Formula=0
SensorId=#LHM-GPU0-Fan0RPM#

[measureGPUvoltage]
Measure=Calc
Formula=0
SensorId=#LHM-GPU0-Voltage#
