;Reads the sensors of CPUdash, GPUdash and RAMdash from one download of data.json (web server of LibreHardwareMonitor).
;The download is asynchronous and does not block Rainmeter. Sensors.lua writes the values into the measures.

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
FinishAction=[!CommandMeasure measureLHMSensors "Read()"]
OnConnectErrorAction=[!CommandMeasure measureLHMSensors "Offline()"]

[measureLHMSensors]
Measure=Script
ScriptFile=#@#Sensors\LibreHardwareMonitor\Sensors.lua
