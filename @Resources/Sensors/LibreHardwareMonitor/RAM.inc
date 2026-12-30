;RAMdash - temperature of the modules from LibreHardwareMonitor.
;RAMdash.lua finds all modules with a sensor and writes the highest temperature into the measure, no sensor IDs needed.

[Variables]
;-- Read the sensors every n updates of the skin --
SensorRate=#LHM-CheckRate#
@IncludeLHM=#@#Sensors\LibreHardwareMonitor\Sensors.inc

[measureLHMSensors]
ScriptFile=#ROOTCONFIGPATH#RAMdash\RAMdash.lua

[measureRAMTemp]
Measure=Calc
Formula=0
