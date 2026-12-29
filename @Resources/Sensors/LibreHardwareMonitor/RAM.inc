;RAMdash - sensor measures for SensorSource=LibreHardwareMonitor.
;Sensor IDs are set in Variables.inc. Sensors.lua writes the values into the measures (Formula).
;Every measure has to be listed in Sensors= below, otherwise its value stays 0.

[Variables]
;-- Read the sensors every n updates of the skin --
SensorRate=#LHM-CheckRate#
@IncludeLHM=#@#Sensors\LibreHardwareMonitor\Sensors.inc

[measureLHMSensors]
Sensors=measureDIMM1Temp|measureDIMM2Temp

[measureDIMM1Temp]
Measure=Calc
Formula=0
SensorId=#LHM-DIMM1-Temp#

[measureDIMM2Temp]
Measure=Calc
Formula=0
SensorId=#LHM-DIMM2-Temp#

[measureRAMTemp]
Measure=Calc
Formula=Max(measureDIMM1Temp, measureDIMM2Temp)
