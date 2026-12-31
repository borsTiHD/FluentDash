;Sensor values of LibreHardwareMonitor for all skins: one download of data.json from its web server. It is
;asynchronous and does not block Rainmeter. The skins send the values to their details windows. A skin sets two variables before it includes this file:
;  SensorScript = measure whose script has ReadSensors() and Offline()
;  SensorRate   = updates of the skin between two downloads
;ReadSensors() finds the sensors by their name (H.hardware() in Helpers.lua), no sensor IDs needed.

;Without LibreHardwareMonitor nothing is downloaded
[measureLHMProcess]
Measure=Process
ProcessName=LibreHardwareMonitor.exe
IfConditionMode=1
IfCondition=measureLHMProcess > 0
IfTrueAction=[!EnableMeasure measureLHMData]
IfFalseAction=[!DisableMeasure measureLHMData][!CommandMeasure #SensorScript# "Offline()"]

[measureLHMData]
Measure=WebParser
URL=http://localhost:8085/data.json
RegExp=(?s)^(.*)$
StringIndex=1
UpdateRate=#SensorRate#
;The download may finish after LibreHardwareMonitor was closed, then the old values would stay
FinishAction=[!CommandMeasure #SensorScript# "if SKIN:GetMeasure('measureLHMProcess'):GetValue() > 0 then ReadSensors() end"]
OnConnectErrorAction=[!CommandMeasure #SensorScript# "Offline()"]
