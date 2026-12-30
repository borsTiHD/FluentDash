;GPUdash - sensor measures from LibreHardwareMonitor.
;GPU.lua finds the graphics card and its sensors by their name, no sensor IDs needed. GPUdash.lua writes the values into the
;measures (Formula). A new measure needs an entry in MEASURES there.

[Variables]
;-- Read the sensors every n updates of the skin --
SensorRate=1
@IncludeLHM=#@#Sensors\LibreHardwareMonitor\Sensors.inc

[measureLHMSensors]
ScriptFile=#ROOTCONFIGPATH#GPUdash\GPUdash.lua

[measureGPUusage]
Measure=Calc
Formula=0

[measureGPUpower]
Measure=Calc
Formula=0

[measureGPUVRAMusage]
Measure=Calc
Formula=0

[measureGPUfanSpeed]
Measure=Calc
Formula=0

[measureGPUTemp]
Measure=Calc
Formula=0

[measureGPUcoreClock]
Measure=Calc
Formula=0

[measureGPUmemoryClock]
Measure=Calc
Formula=0

[measureGPUHotSpotTemp]
Measure=Calc
Formula=0

[measureGPUVRAMTemp]
Measure=Calc
Formula=0

[measureGPU3D]
Measure=Calc
Formula=0

[measureGPUVideo]
Measure=Calc
Formula=0

[measureGPUMemCtrl]
Measure=Calc
Formula=0

[measureGPUfanRPM]
Measure=Calc
Formula=0

[measureGPUvoltage]
Measure=Calc
Formula=0
