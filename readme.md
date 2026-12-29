Original by: https://github.com/Mazeby/FluentDash  
Adapted to my own needs :)

## Sensors

CPUdash (8core), GPUdash, SSDdash, COOLINGdash and RAMdash (temperature only) can read their sensors from two sources. Set `SensorSource` in `Variables.inc` and refresh the skins:

- `LibreHardwareMonitor`: needs [LibreHardwareMonitor](https://github.com/LibreHardwareMonitor/LibreHardwareMonitor) with its web server running (Options > Remote Web Server > Run, port 8085) and the [LibreMeter](https://github.com/abichinger/LibreMeter) plugin.
- `HWiNFO`: needs HWiNFO with shared memory support enabled and the HWiNFO plugin (`@Resources/RedistrutablePlugin`).

The sensor IDs in `Variables.inc` depend on your hardware. For LibreHardwareMonitor you find them at http://localhost:8085/data.json (`SensorId`). If an ID does not exist, its value stays 0 and the Rainmeter log names it. SSDdash and COOLINGdash need no IDs with LibreHardwareMonitor and show new drives and fans by themselves.

## Size

RAMdash and the details windows use the zoom of Rainmeter 5: hold Ctrl+Alt, click the skin and drag an edge, or use its context menu (Settings > Zoom). The mouse wheel changes the size of all details windows. `SkinZoom` in `Variables.inc` sets the size of the other skins (and NETdash), refresh them after a change.
