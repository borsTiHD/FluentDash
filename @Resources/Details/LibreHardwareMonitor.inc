;Sensor values of the details windows for SensorSource=LibreHardwareMonitor.
;The script of the window reads all values from one download of data.json and finds the sensors by their name, no
;LibreMeter plugin needed. The download is asynchronous and does not block Rainmeter.

[measureLHMProcess]
Measure=Process
ProcessName=LibreHardwareMonitor.exe
IfConditionMode=1
IfCondition=measureLHMProcess > 0
IfTrueAction=[!EnableMeasure measureLHMData]
IfFalseAction=[!DisableMeasure measureLHMData][!CommandMeasure measureDetails "Offline()"]

[measureLHMData]
Measure=WebParser
URL=http://localhost:8085/data.json
RegExp=(?s)^(.*)$
StringIndex=1
UpdateRate=#DetailsSensorRate#
FinishAction=[!CommandMeasure measureDetails "ReadSensors()"]
OnConnectErrorAction=[!CommandMeasure measureDetails "Offline()"]
