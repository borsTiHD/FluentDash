;RAMdash - sensor measures for SensorSource=HWiNFO.
;There are no HWiNFO sensor IDs for the RAM temperature yet, so the temperature is hidden.
;To show it, read the IDs from HWiNFO, turn measureRAMTemp into a HWiNFO measure (see GPU.inc)
;and remove the Hidden=1 sections.

[measureRAMTemp]
Measure=Calc
Formula=0

[RAMTempText]
Hidden=1

[RAMTemp]
Hidden=1
