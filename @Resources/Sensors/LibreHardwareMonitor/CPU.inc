;CPUdash - sensor values for SensorSource=LibreHardwareMonitor.
;Cores.lua reads all values from one download of data.json and finds the sensors by their name.
;Only pump and fan need a sensor ID (Variables.inc). The download is asynchronous and does not block Rainmeter.

[measureLHMProcess]
Measure=Process
ProcessName=LibreHardwareMonitor.exe
IfConditionMode=1
IfCondition=measureLHMProcess > 0
IfTrueAction=[!EnableMeasure measureLHMData]
IfFalseAction=[!DisableMeasure measureLHMData][!CommandMeasure measureCPUscript "Offline()"]

[measureLHMData]
Measure=WebParser
URL=http://localhost:8085/data.json
RegExp=(?s)^(.*)$
StringIndex=1
UpdateRate=1
FinishAction=[!CommandMeasure measureCPUscript "ReadSensors()"]
OnConnectErrorAction=[!CommandMeasure measureCPUscript "Offline()"]
