;SSDdash - sensor measures for SensorSource=LibreHardwareMonitor.
;Sensor IDs are set in Variables.inc. The measures start disabled, Guard.inc enables them.
;Every LibreMeter measure has to be listed in Sensors= below, otherwise it stays disabled.

[Variables]
@IncludeGuard=#@#Sensors\LibreHardwareMonitor\Guard.inc

[MeasureLHMGuard]
Sensors=MeasureDrive1Life|MeasureDrive1Temp|MeasureDrive1ReadBytes|MeasureDrive1WriteBytes|MeasureDrive2Temp|MeasureDrive2ReadBytes|MeasureDrive2WriteBytes|MeasureDrive4Life|MeasureDrive4Temp|MeasureDrive4ReadBytes|MeasureDrive4WriteBytes|MeasureDrive5Life|MeasureDrive5Temp|MeasureDrive5ReadBytes|MeasureDrive5WriteBytes|MeasureDrive6Life|MeasureDrive6Temp|MeasureDrive6ReadBytes|MeasureDrive6WriteBytes

[MeasureDrive1Life]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-Drive1#/level/20
Disabled=1

[MeasureDrive1Temp]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-Drive1#/temperature/0
Disabled=1

[MeasureDrive1ReadBytes]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-Drive1#/throughput/54
Disabled=1

[MeasureDrive1WriteBytes]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-Drive1#/throughput/55
Disabled=1

[MeasureDrive2Temp]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-Drive2#/temperature/0
Disabled=1

[MeasureDrive2ReadBytes]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-Drive2#/throughput/54
Disabled=1

[MeasureDrive2WriteBytes]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-Drive2#/throughput/55
Disabled=1

[MeasureDrive4Life]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-Drive4#/level/20
Disabled=1

[MeasureDrive4Temp]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-Drive4#/temperature/0
Disabled=1

[MeasureDrive4ReadBytes]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-Drive4#/throughput/54
Disabled=1

[MeasureDrive4WriteBytes]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-Drive4#/throughput/55
Disabled=1

[MeasureDrive5Life]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-Drive5#/level/20
Disabled=1

[MeasureDrive5Temp]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-Drive5#/temperature/0
Disabled=1

[MeasureDrive5ReadBytes]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-Drive5#/throughput/54
Disabled=1

[MeasureDrive5WriteBytes]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-Drive5#/throughput/55
Disabled=1

[MeasureDrive6Life]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-Drive6#/level/20
Disabled=1

[MeasureDrive6Temp]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-Drive6#/temperature/0
Disabled=1

[MeasureDrive6ReadBytes]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-Drive6#/throughput/54
Disabled=1

[MeasureDrive6WriteBytes]
Measure=Plugin
Plugin=LibreMeter
SensorId=#LHM-Drive6#/throughput/55
Disabled=1

;-- LibreHardwareMonitor reports bytes per second, the skins show MB/s --

[MeasureDrive1Read]
Measure=Calc
Formula=(MeasureDrive1ReadBytes / 1048576)

[MeasureDrive1Write]
Measure=Calc
Formula=(MeasureDrive1WriteBytes / 1048576)

[MeasureDrive2Read]
Measure=Calc
Formula=(MeasureDrive2ReadBytes / 1048576)

[MeasureDrive2Write]
Measure=Calc
Formula=(MeasureDrive2WriteBytes / 1048576)

[MeasureDrive4Read]
Measure=Calc
Formula=(MeasureDrive4ReadBytes / 1048576)

[MeasureDrive4Write]
Measure=Calc
Formula=(MeasureDrive4WriteBytes / 1048576)

[MeasureDrive5Read]
Measure=Calc
Formula=(MeasureDrive5ReadBytes / 1048576)

[MeasureDrive5Write]
Measure=Calc
Formula=(MeasureDrive5WriteBytes / 1048576)

[MeasureDrive6Read]
Measure=Calc
Formula=(MeasureDrive6ReadBytes / 1048576)

[MeasureDrive6Write]
Measure=Calc
Formula=(MeasureDrive6WriteBytes / 1048576)

;-- There are no drive warning/failure sensors in LibreHardwareMonitor, so no "Error" here --

[Drive1Status]
MeasureName=MeasureDrive1Life
MeasureName2=MeasureDrive1Temp
Text='Life: %1% - Temp: %2°C'

[Drive2Status]
MeasureName=MeasureDrive2Temp
Text='Life: na - Temp: %1°C'

[Drive4Status]
MeasureName=MeasureDrive4Life
MeasureName2=MeasureDrive4Temp
Text='Life: %1% - Temp: %2°C'

[Drive5Status]
MeasureName=MeasureDrive5Life
MeasureName2=MeasureDrive5Temp
Text='Life: %1% - Temp: %2°C'

[Drive6Status]
MeasureName=MeasureDrive6Life
MeasureName2=MeasureDrive6Temp
Text='Life: %1% - Temp: %2°C'
