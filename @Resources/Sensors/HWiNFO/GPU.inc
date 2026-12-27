;GPUdash - sensor measures for SensorSource=HWiNFO.
;Sensor IDs are set in Variables.inc.

[measureGPUusage]
Measure=Plugin
Plugin=HWiNFO.dll
HWiNFOSensorId=#HWiNFO-GPU0-SensorId#
HWiNFOSensorInstance=#HWiNFO-GPU0-SensorInstance#
HWiNFOEntryId=#HWiNFO-GPU0-Usage#
HWiNFOType=CurrentValue

[measureGPUpower]
Measure=Plugin
Plugin=HWiNFO.dll
HWiNFOSensorId=#HWiNFO-GPU0-SensorId#
HWiNFOSensorInstance=#HWiNFO-GPU0-SensorInstance#
HWiNFOEntryId=#HWiNFO-GPU0-Power#
HWiNFOType=CurrentValue

[measureGPUVRAMusage]
Measure=Plugin
Plugin=HWiNFO.dll
HWiNFOSensorId=#HWiNFO-GPU0-SensorId#
HWiNFOSensorInstance=#HWiNFO-GPU0-SensorInstance#
HWiNFOEntryId=#HWiNFO-GPU0-VRAMUsage#
HWiNFOType=CurrentValue

[measureGPUfanSpeed]
Measure=Plugin
Plugin=HWiNFO.dll
HWiNFOSensorId=#HWiNFO-GPU0-SensorId#
HWiNFOSensorInstance=#HWiNFO-GPU0-SensorInstance#
HWiNFOEntryId=#HWiNFO-GPU0-Fan0#
HWiNFOType=CurrentValue

[measureGPUTemp]
Measure=Plugin
Plugin=HWiNFO.dll
HWiNFOSensorId=#HWiNFO-GPU0-SensorId#
HWiNFOSensorInstance=#HWiNFO-GPU0-SensorInstance#
HWiNFOEntryId=#HWiNFO-GPU0-Temp#
HWiNFOType=CurrentValue

[measureGPUcoreClock]
Measure=Plugin
Plugin=HWiNFO.dll
HWiNFOSensorId=#HWiNFO-GPU0-SensorId#
HWiNFOSensorInstance=#HWiNFO-GPU0-SensorInstance#
HWiNFOEntryId=#HWiNFO-GPU0-CoreClock#
HWiNFOType=CurrentValue

[measureGPUmemoryClock]
Measure=Plugin
Plugin=HWiNFO.dll
HWiNFOSensorId=#HWiNFO-GPU0-SensorId#
HWiNFOSensorInstance=#HWiNFO-GPU0-SensorInstance#
HWiNFOEntryId=#HWiNFO-GPU0-VRAMClock#
HWiNFOType=CurrentValue

[measureGPUvoltage]
Measure=Plugin
Plugin=HWiNFO.dll
HWiNFOSensorId=#HWiNFO-GPU0-SensorId#
HWiNFOSensorInstance=#HWiNFO-GPU0-SensorInstance#
HWiNFOEntryId=#HWiNFO-GPU0-Voltage#
HWiNFOType=CurrentValue

;There are no HWiNFO sensor IDs for the following values yet, so they are hidden.
;To show one, read its ID from HWiNFO, turn its measure into a HWiNFO measure and remove its Hidden=1 sections.

[measureGPUHotSpotTemp]
Measure=Calc
Formula=0

[HotSpotTempHistory]
Hidden=1

[HotSpotTempText]
Hidden=1

[HotSpotTemp]
Hidden=1

[measureGPUVRAMTemp]
Measure=Calc
Formula=0

[VRAMTempHistory]
Hidden=1

[VRAMTempText]
Hidden=1

[VRAMTemp]
Hidden=1

[measureGPU3D]
Measure=Calc
Formula=0

[Engine3DHistory]
Hidden=1

[Engine3DText]
Hidden=1

[Engine3D]
Hidden=1

[measureGPUVideo]
Measure=Calc
Formula=0

[EngineVideoHistory]
Hidden=1

[EngineVideoText]
Hidden=1

[EngineVideo]
Hidden=1

[measureGPUMemCtrl]
Measure=Calc
Formula=0

[MemCtrlHistory]
Hidden=1

[MemCtrlText]
Hidden=1

[MemCtrl]
Hidden=1

[measureGPUfanRPM]
Measure=Calc
Formula=0

[FanSpeedSecond]
Hidden=1
