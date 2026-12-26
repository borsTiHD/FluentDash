;Protects Rainmeter from freezing.
;
;LibreMeter requests every sensor synchronously from http://localhost:8085. If LibreHardwareMonitor
;is not running, each measure blocks Rainmeter for seconds. If a SensorId does not exist, the web
;server never answers and the measure blocks until its timeout (100 seconds).
;Therefore a LibreMeter measure is only enabled while LibreHardwareMonitor is running and lists its SensorId.

;Has to be the first measure, so that it can disable the others before they are updated
[MeasureLHMProcess]
Measure=Process
ProcessName=LibreHardwareMonitor.exe
IfConditionMode=1
IfCondition=MeasureLHMProcess > 0
IfTrueAction=[!EnableMeasure MeasureLHMData]
IfFalseAction=[!DisableMeasure MeasureLHMData][!CommandMeasure MeasureLHMGuard "Offline()"]

;Asynchronous, does not block Rainmeter
[MeasureLHMData]
Measure=WebParser
URL=http://localhost:8085/data.json
RegExp=(?s)^(.*)$
StringIndex=1
UpdateRate=#LHM-CheckRate#
FinishAction=[!CommandMeasure MeasureLHMGuard "Check()"]
OnConnectErrorAction=[!CommandMeasure MeasureLHMGuard "Offline()"]

[MeasureLHMGuard]
Measure=Script
ScriptFile=#@#Sensors\LibreHardwareMonitor\Guard.lua
