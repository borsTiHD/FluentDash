;COOLINGdash - fans and temperatures for SensorSource=HWiNFO.
;Sensor IDs are set in Variables.inc. For another sensor add a block with the next number, Cooling.lua finds it:
;  Kind  = CPU (the hottest one is shown), GPU, SSD, HDD, Fan or Pump
;  Label = name in the skin

[measureCooling1]
Measure=Plugin
Plugin=HWiNFO.dll
Kind=CPU
Label=Core
HWiNFOSensorId=#HWiNFO-CPU-SensorId-DTS#
HWiNFOSensorInstance=#HWiNFO-CPU-SensorInstance#
HWiNFOEntryId=#HWiNFO-CPU-CoreTemp#00
HWiNFOType=CurrentValue

[measureCooling2]
Measure=Plugin
Plugin=HWiNFO.dll
Kind=CPU
Label=Core
HWiNFOSensorId=#HWiNFO-CPU-SensorId-DTS#
HWiNFOSensorInstance=#HWiNFO-CPU-SensorInstance#
HWiNFOEntryId=#HWiNFO-CPU-CoreTemp#01
HWiNFOType=CurrentValue

[measureCooling3]
Measure=Plugin
Plugin=HWiNFO.dll
Kind=CPU
Label=Core
HWiNFOSensorId=#HWiNFO-CPU-SensorId-DTS#
HWiNFOSensorInstance=#HWiNFO-CPU-SensorInstance#
HWiNFOEntryId=#HWiNFO-CPU-CoreTemp#02
HWiNFOType=CurrentValue

[measureCooling4]
Measure=Plugin
Plugin=HWiNFO.dll
Kind=CPU
Label=Core
HWiNFOSensorId=#HWiNFO-CPU-SensorId-DTS#
HWiNFOSensorInstance=#HWiNFO-CPU-SensorInstance#
HWiNFOEntryId=#HWiNFO-CPU-CoreTemp#03
HWiNFOType=CurrentValue

[measureCooling5]
Measure=Plugin
Plugin=HWiNFO.dll
Kind=CPU
Label=Core
HWiNFOSensorId=#HWiNFO-CPU-SensorId-DTS#
HWiNFOSensorInstance=#HWiNFO-CPU-SensorInstance#
HWiNFOEntryId=#HWiNFO-CPU-CoreTemp#04
HWiNFOType=CurrentValue

[measureCooling6]
Measure=Plugin
Plugin=HWiNFO.dll
Kind=CPU
Label=Core
HWiNFOSensorId=#HWiNFO-CPU-SensorId-DTS#
HWiNFOSensorInstance=#HWiNFO-CPU-SensorInstance#
HWiNFOEntryId=#HWiNFO-CPU-CoreTemp#05
HWiNFOType=CurrentValue

[measureCooling7]
Measure=Plugin
Plugin=HWiNFO.dll
Kind=CPU
Label=Core
HWiNFOSensorId=#HWiNFO-CPU-SensorId-DTS#
HWiNFOSensorInstance=#HWiNFO-CPU-SensorInstance#
HWiNFOEntryId=#HWiNFO-CPU-CoreTemp#06
HWiNFOType=CurrentValue

[measureCooling8]
Measure=Plugin
Plugin=HWiNFO.dll
Kind=CPU
Label=Core
HWiNFOSensorId=#HWiNFO-CPU-SensorId-DTS#
HWiNFOSensorInstance=#HWiNFO-CPU-SensorInstance#
HWiNFOEntryId=#HWiNFO-CPU-CoreTemp#07
HWiNFOType=CurrentValue

[measureCooling9]
Measure=Plugin
Plugin=HWiNFO.dll
Kind=GPU
Label=Chip
HWiNFOSensorId=#HWiNFO-GPU0-SensorId#
HWiNFOSensorInstance=#HWiNFO-GPU0-SensorInstance#
HWiNFOEntryId=#HWiNFO-GPU0-Temp#
HWiNFOType=CurrentValue

[measureCooling10]
Measure=Plugin
Plugin=HWiNFO.dll
Kind=SSD
Label=SSD 970
HWiNFOSensorId=#HWiNFO-SSD970-1TB-SensorId#
HWiNFOSensorInstance=#HWiNFO-SSD970-1TB-SensorInstance#
HWiNFOEntryId=#HWiNFO-SSD970-1TB-Temp#
HWiNFOType=CurrentValue

[measureCooling11]
Measure=Plugin
Plugin=HWiNFO.dll
Kind=HDD
Label=ST4000
HWiNFOSensorId=#HWiNFO-ST4000-4TB-SensorId#
HWiNFOSensorInstance=#HWiNFO-ST4000-4TB-SensorInstance#
HWiNFOEntryId=#HWiNFO-ST4000-4TB-Temp#
HWiNFOType=CurrentValue

[measureCooling12]
Measure=Plugin
Plugin=HWiNFO.dll
Kind=SSD
Label=SSD 860
HWiNFOSensorId=#HWiNFO-SSD860-1TB-SensorId#
HWiNFOSensorInstance=#HWiNFO-SSD860-1TB-SensorInstance#
HWiNFOEntryId=#HWiNFO-SSD860-1TB-Temp#
HWiNFOType=CurrentValue

[measureCooling13]
Measure=Plugin
Plugin=HWiNFO.dll
Kind=SSD
Label=SSD 990
HWiNFOSensorId=#HWiNFO-SSD990-2TB-SensorId#
HWiNFOSensorInstance=#HWiNFO-SSD990-2TB-SensorInstance#
HWiNFOEntryId=#HWiNFO-SSD990-2TB-Temp#
HWiNFOType=CurrentValue

[measureCooling14]
Measure=Plugin
Plugin=HWiNFO.dll
Kind=SSD
Label=SSD 950
HWiNFOSensorId=#HWiNFO-SSD950-500GB-SensorId#
HWiNFOSensorInstance=#HWiNFO-SSD950-500GB-SensorInstance#
HWiNFOEntryId=#HWiNFO-SSD950-500GB-Temp#
HWiNFOType=CurrentValue

[measureCooling15]
Measure=Plugin
Plugin=HWiNFO.dll
Kind=Fan
Label=SYS Fan
HWiNFOSensorId=#HWiNFO-MOBO-SensorId#
HWiNFOSensorInstance=#HWiNFO-MOBO-SensorInstance#
HWiNFOEntryId=#HWiNFO-MOBO-SYS1-Fan#
HWiNFOType=CurrentValue

[measureCooling16]
Measure=Plugin
Plugin=HWiNFO.dll
Kind=Pump
Label=Pump
HWiNFOSensorId=#HWiNFO-MOBO-SensorId#
HWiNFOSensorInstance=#HWiNFO-MOBO-SensorInstance#
HWiNFOEntryId=#HWiNFO-MOBO-PUMP-Fan#
HWiNFOType=CurrentValue
