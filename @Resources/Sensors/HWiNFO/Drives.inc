;SSDdash - temperature, life and drive status for SensorSource=HWiNFO.
;Sensor IDs and drive letters (HWiNFO-...-Letters) are set in Variables.inc.
;For another drive add a block with the next number, Drives.lua finds it. Drives without Life count as hard disks.

[measureHWiNFO1Temp]
Measure=Plugin
Plugin=HWiNFO.dll
Letters=#HWiNFO-SSD970-1TB-Letters#
HWiNFOSensorId=#HWiNFO-SSD970-1TB-SensorId#
HWiNFOSensorInstance=#HWiNFO-SSD970-1TB-SensorInstance#
HWiNFOEntryId=#HWiNFO-SSD970-1TB-Temp#
HWiNFOType=CurrentValue

[measureHWiNFO1Life]
Measure=Plugin
Plugin=HWiNFO.dll
HWiNFOSensorId=#HWiNFO-SSD970-1TB-SensorId#
HWiNFOSensorInstance=#HWiNFO-SSD970-1TB-SensorInstance#
HWiNFOEntryId=#HWiNFO-SSD970-1TB-Life#
HWiNFOType=CurrentValue

[measureHWiNFO1Warning]
Measure=Plugin
Plugin=HWiNFO.dll
HWiNFOSensorId=#HWiNFO-SSD970-1TB-SensorId#
HWiNFOSensorInstance=#HWiNFO-SSD970-1TB-SensorInstance#
HWiNFOEntryId=#HWiNFO-SSD970-1TB-Warning#
HWiNFOType=CurrentValue

[measureHWiNFO1Failure]
Measure=Plugin
Plugin=HWiNFO.dll
HWiNFOSensorId=#HWiNFO-SSD970-1TB-SensorId#
HWiNFOSensorInstance=#HWiNFO-SSD970-1TB-SensorInstance#
HWiNFOEntryId=#HWiNFO-SSD970-1TB-Failure#
HWiNFOType=CurrentValue

[measureHWiNFO2Temp]
Measure=Plugin
Plugin=HWiNFO.dll
Letters=#HWiNFO-ST4000-4TB-Letters#
HWiNFOSensorId=#HWiNFO-ST4000-4TB-SensorId#
HWiNFOSensorInstance=#HWiNFO-ST4000-4TB-SensorInstance#
HWiNFOEntryId=#HWiNFO-ST4000-4TB-Temp#
HWiNFOType=CurrentValue

[measureHWiNFO2Warning]
Measure=Plugin
Plugin=HWiNFO.dll
HWiNFOSensorId=#HWiNFO-ST4000-4TB-SensorId#
HWiNFOSensorInstance=#HWiNFO-ST4000-4TB-SensorInstance#
HWiNFOEntryId=#HWiNFO-ST4000-4TB-Warning#
HWiNFOType=CurrentValue

[measureHWiNFO2Failure]
Measure=Plugin
Plugin=HWiNFO.dll
HWiNFOSensorId=#HWiNFO-ST4000-4TB-SensorId#
HWiNFOSensorInstance=#HWiNFO-ST4000-4TB-SensorInstance#
HWiNFOEntryId=#HWiNFO-ST4000-4TB-Failure#
HWiNFOType=CurrentValue

[measureHWiNFO3Temp]
Measure=Plugin
Plugin=HWiNFO.dll
Letters=#HWiNFO-SSD860-1TB-Letters#
HWiNFOSensorId=#HWiNFO-SSD860-1TB-SensorId#
HWiNFOSensorInstance=#HWiNFO-SSD860-1TB-SensorInstance#
HWiNFOEntryId=#HWiNFO-SSD860-1TB-Temp#
HWiNFOType=CurrentValue

[measureHWiNFO3Life]
Measure=Plugin
Plugin=HWiNFO.dll
HWiNFOSensorId=#HWiNFO-SSD860-1TB-SensorId#
HWiNFOSensorInstance=#HWiNFO-SSD860-1TB-SensorInstance#
HWiNFOEntryId=#HWiNFO-SSD860-1TB-Life#
HWiNFOType=CurrentValue

[measureHWiNFO3Warning]
Measure=Plugin
Plugin=HWiNFO.dll
HWiNFOSensorId=#HWiNFO-SSD860-1TB-SensorId#
HWiNFOSensorInstance=#HWiNFO-SSD860-1TB-SensorInstance#
HWiNFOEntryId=#HWiNFO-SSD860-1TB-Warning#
HWiNFOType=CurrentValue

[measureHWiNFO3Failure]
Measure=Plugin
Plugin=HWiNFO.dll
HWiNFOSensorId=#HWiNFO-SSD860-1TB-SensorId#
HWiNFOSensorInstance=#HWiNFO-SSD860-1TB-SensorInstance#
HWiNFOEntryId=#HWiNFO-SSD860-1TB-Failure#
HWiNFOType=CurrentValue

[measureHWiNFO4Temp]
Measure=Plugin
Plugin=HWiNFO.dll
Letters=#HWiNFO-SSD990-2TB-Letters#
HWiNFOSensorId=#HWiNFO-SSD990-2TB-SensorId#
HWiNFOSensorInstance=#HWiNFO-SSD990-2TB-SensorInstance#
HWiNFOEntryId=#HWiNFO-SSD990-2TB-Temp#
HWiNFOType=CurrentValue

[measureHWiNFO4Life]
Measure=Plugin
Plugin=HWiNFO.dll
HWiNFOSensorId=#HWiNFO-SSD990-2TB-SensorId#
HWiNFOSensorInstance=#HWiNFO-SSD990-2TB-SensorInstance#
HWiNFOEntryId=#HWiNFO-SSD990-2TB-Life#
HWiNFOType=CurrentValue

[measureHWiNFO4Warning]
Measure=Plugin
Plugin=HWiNFO.dll
HWiNFOSensorId=#HWiNFO-SSD990-2TB-SensorId#
HWiNFOSensorInstance=#HWiNFO-SSD990-2TB-SensorInstance#
HWiNFOEntryId=#HWiNFO-SSD990-2TB-Warning#
HWiNFOType=CurrentValue

[measureHWiNFO4Failure]
Measure=Plugin
Plugin=HWiNFO.dll
HWiNFOSensorId=#HWiNFO-SSD990-2TB-SensorId#
HWiNFOSensorInstance=#HWiNFO-SSD990-2TB-SensorInstance#
HWiNFOEntryId=#HWiNFO-SSD990-2TB-Failure#
HWiNFOType=CurrentValue

[measureHWiNFO5Temp]
Measure=Plugin
Plugin=HWiNFO.dll
Letters=#HWiNFO-SSD950-500GB-Letters#
HWiNFOSensorId=#HWiNFO-SSD950-500GB-SensorId#
HWiNFOSensorInstance=#HWiNFO-SSD950-500GB-SensorInstance#
HWiNFOEntryId=#HWiNFO-SSD950-500GB-Temp#
HWiNFOType=CurrentValue

[measureHWiNFO5Life]
Measure=Plugin
Plugin=HWiNFO.dll
HWiNFOSensorId=#HWiNFO-SSD950-500GB-SensorId#
HWiNFOSensorInstance=#HWiNFO-SSD950-500GB-SensorInstance#
HWiNFOEntryId=#HWiNFO-SSD950-500GB-Life#
HWiNFOType=CurrentValue

[measureHWiNFO5Warning]
Measure=Plugin
Plugin=HWiNFO.dll
HWiNFOSensorId=#HWiNFO-SSD950-500GB-SensorId#
HWiNFOSensorInstance=#HWiNFO-SSD950-500GB-SensorInstance#
HWiNFOEntryId=#HWiNFO-SSD950-500GB-Warning#
HWiNFOType=CurrentValue

[measureHWiNFO5Failure]
Measure=Plugin
Plugin=HWiNFO.dll
HWiNFOSensorId=#HWiNFO-SSD950-500GB-SensorId#
HWiNFOSensorInstance=#HWiNFO-SSD950-500GB-SensorInstance#
HWiNFOEntryId=#HWiNFO-SSD950-500GB-Failure#
HWiNFOType=CurrentValue
