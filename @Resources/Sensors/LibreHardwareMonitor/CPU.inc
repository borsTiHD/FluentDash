;CPUdash - sensor measures for SensorSource=LibreHardwareMonitor.
;Sensor IDs are set in Variables.inc. Sensors.lua writes the values into the measures (Formula).
;Every measure has to be listed in Sensors= below, otherwise its value stays 0.

[Variables]
;-- Read the sensors every n updates of the skin --
SensorRate=1
@IncludeLHM=#@#Sensors\LibreHardwareMonitor\Sensors.inc

[measureLHMSensors]
Sensors=measureCPUPowerUsage|measureCPUVoltage|measureCPU0speed|measureCPU1speed|measureCPU2speed|measureCPU3speed|measureCPU4speed|measureCPU5speed|measureCPU6speed|measureCPU7speed|measureCPU0Temp|measureCPU1Temp|measureCPU2Temp|measureCPU3Temp|measureCPU4Temp|measureCPU5Temp|measureCPU6Temp|measureCPU7Temp|measurePUMPfan|measureSYS1fan

[measureCPUPowerUsage]
Measure=Calc
Formula=0
SensorId=#LHM-CPU-PowerUsage#

[measureCPUVoltage]
Measure=Calc
Formula=0
SensorId=#LHM-CPU-Voltage#

[measureCPU0speed]
Measure=Calc
Formula=0
SensorId=#LHM-CPU-Core0Clock#

[measureCPU1speed]
Measure=Calc
Formula=0
SensorId=#LHM-CPU-Core1Clock#

[measureCPU2speed]
Measure=Calc
Formula=0
SensorId=#LHM-CPU-Core2Clock#

[measureCPU3speed]
Measure=Calc
Formula=0
SensorId=#LHM-CPU-Core3Clock#

[measureCPU4speed]
Measure=Calc
Formula=0
SensorId=#LHM-CPU-Core4Clock#

[measureCPU5speed]
Measure=Calc
Formula=0
SensorId=#LHM-CPU-Core5Clock#

[measureCPU6speed]
Measure=Calc
Formula=0
SensorId=#LHM-CPU-Core6Clock#

[measureCPU7speed]
Measure=Calc
Formula=0
SensorId=#LHM-CPU-Core7Clock#

[measureCPU0Temp]
Measure=Calc
Formula=0
SensorId=#LHM-CPU-Core0Temp#

[measureCPU1Temp]
Measure=Calc
Formula=0
SensorId=#LHM-CPU-Core1Temp#

[measureCPU2Temp]
Measure=Calc
Formula=0
SensorId=#LHM-CPU-Core2Temp#

[measureCPU3Temp]
Measure=Calc
Formula=0
SensorId=#LHM-CPU-Core3Temp#

[measureCPU4Temp]
Measure=Calc
Formula=0
SensorId=#LHM-CPU-Core4Temp#

[measureCPU5Temp]
Measure=Calc
Formula=0
SensorId=#LHM-CPU-Core5Temp#

[measureCPU6Temp]
Measure=Calc
Formula=0
SensorId=#LHM-CPU-Core6Temp#

[measureCPU7Temp]
Measure=Calc
Formula=0
SensorId=#LHM-CPU-Core7Temp#

[measurePUMPfan]
Measure=Calc
Formula=0
SensorId=#LHM-MOBO-PUMP-Fan#

[measureSYS1fan]
Measure=Calc
Formula=0
SensorId=#LHM-MOBO-SYS1-Fan#
