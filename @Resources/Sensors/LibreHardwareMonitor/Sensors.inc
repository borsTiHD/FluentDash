;Downloads data.json for GPUdash and RAMdash (web server of LibreHardwareMonitor). The download is asynchronous and does not
;block Rainmeter. The script of the skin (ScriptFile in GPU.inc and RAM.inc) reads it and writes the values into the measures.

;Without LibreHardwareMonitor nothing is downloaded
[measureLHMProcess]
Measure=Process
ProcessName=LibreHardwareMonitor.exe
IfConditionMode=1
IfCondition=measureLHMProcess > 0
IfTrueAction=[!EnableMeasure measureLHMData]
IfFalseAction=[!DisableMeasure measureLHMData][!CommandMeasure measureLHMSensors "Offline()"]

[measureLHMData]
Measure=WebParser
URL=http://localhost:8085/data.json
RegExp=(?s)^(.*)$
StringIndex=1
UpdateRate=#SensorRate#
FinishAction=[!CommandMeasure measureLHMSensors "ReadSensors()"]
OnConnectErrorAction=[!CommandMeasure measureLHMSensors "Offline()"]

[measureLHMSensors]
Measure=Script
