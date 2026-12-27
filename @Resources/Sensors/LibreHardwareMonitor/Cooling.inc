;COOLINGdash - fans and temperatures for SensorSource=LibreHardwareMonitor.
;Cooling.lua reads all values from one download of data.json and finds the sensors by their name.
;No sensor IDs and no LibreMeter plugin needed. The download is asynchronous and does not block Rainmeter.

[measureLHMProcess]
Measure=Process
ProcessName=LibreHardwareMonitor.exe
IfConditionMode=1
IfCondition=measureLHMProcess > 0
IfTrueAction=[!EnableMeasure measureLHMData]
IfFalseAction=[!DisableMeasure measureLHMData][!CommandMeasure measureCooling "Offline()"]

[measureLHMData]
Measure=WebParser
URL=http://localhost:8085/data.json
RegExp=(?s)^(.*)$
StringIndex=1
UpdateRate=1
FinishAction=[!CommandMeasure measureCooling "ReadLHM()"]
OnConnectErrorAction=[!CommandMeasure measureCooling "Offline()"]
