;RAMdash - temperature of the modules from LibreHardwareMonitor.
;RAMdash.lua finds all modules with a sensor and writes the highest temperature into the measure, no sensor IDs needed.

[Variables]
SensorScript=measureLHMSensors
SensorRate=#LHM-CheckRate#
@IncludeLHM=#@#Sensors\LibreHardwareMonitor\Sensors.inc

[measureLHMSensors]
Measure=Script
ScriptFile=#ROOTCONFIGPATH#RAMdash\RAMdash.lua

[measureRAMTemp]
Measure=Calc
Formula=0
