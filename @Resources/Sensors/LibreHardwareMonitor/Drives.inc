;SSDdash - temperature and life for SensorSource=LibreHardwareMonitor.
;Drives.lua reads all values from one download of data.json and finds the sensors by the Windows disk number.
;No sensor IDs and no LibreMeter plugin needed. The download is asynchronous and does not block Rainmeter.

[measureLHMProcess]
Measure=Process
ProcessName=LibreHardwareMonitor.exe
IfConditionMode=1
IfCondition=measureLHMProcess > 0
IfTrueAction=[!EnableMeasure measureLHMData]
IfFalseAction=[!DisableMeasure measureLHMData][!CommandMeasure measureDrives "Offline()"]

[measureLHMData]
Measure=WebParser
URL=http://localhost:8085/data.json
RegExp=(?s)^(.*)$
StringIndex=1
UpdateRate=#LHM-CheckRate#
FinishAction=[!CommandMeasure measureDrives "ReadLHM()"]
OnConnectErrorAction=[!CommandMeasure measureDrives "Offline()"]
