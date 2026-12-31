# AGENTS.md

Rainmeter skin collection "FrostDash" by borsTiHD, based on maze404/FluentDash (maze404 was formerly Mazeby). Each subfolder is one widget skin. `scripts\test.ps1` runs the tests (see Tests), the look has to be checked by hand (reload the skin in Rainmeter). `scripts` also builds the installable package (see Releases).

## Layout & wiring

- Root `Variables.inc` is the central config; every dash includes it with `@include=../Variables.inc`. It holds the font, colors, user options, the drives to show (`DriveLetters`), network adapter + ping target, weather `WeatherUnit`, and the options for LibreHardwareMonitor. When a measure needs a new value, add a variable here and reference it with `#VarName#`. Variables nobody uses are removed (`Static` finds them).
- `#@#` is Rainmeter's built-in path for the skin's `@Resources\` folder (used for fonts, sensors, etc.).
- Dash panels: `CPUdash` adapts to the cores of the CPU (see below); `MUSICdash` shows and controls what Windows is playing, no add-on needed (see below); `WEATHERdash` shows the weather from Open-Meteo.com (see below); `NETWORKdash` (asks the FRITZ!Box, see below); `BATTERYdash` shows the charge of wireless devices (see below); `NOTESdash`, `DATEdash` are self-contained. `RAMdash` reads everything from Windows except the module temperature. All skins have to work on any PC, values of this PC belong into `UserSettings.inc`.

## Documentation

- `readme.md` is short and only for users: picture, features, installation, links. Everything else belongs into `docs`: `skins.md` (pictures of every skin), `customization.md` (look), `setup.md` (sensors, devices, problems), `releasing.md` (maintainers).
- `docs` is not part of the package, so nothing in it may be needed there.
- The pictures are in `docs/images` (WebP). They only show made-up values, no real IP address, place, program, device or note. Take them with a copy of the skins and a `Rainmeter.ini` of its own (`Rainmeter.exe <path>\Rainmeter.ini` starts a second instance), in front of a neutral wallpaper.

## Do not edit runtime-written files

- `NOTESdash\Notes.txt`, `Notes2.txt` and `Notes3.txt` are the notes of the user, one file per page. `Notes.lua` writes them when the text field loses the focus. They are private and in `.gitignore`, never commit them.
- `UserSettings.inc` has everything the user has set: changed values, hidden parts, snapping and the place for the weather. It is private and in `.gitignore`, never commit it. Scripts read and write it only with `@Resources\UserSettings.lua`, which reads it again before it writes, because several skins use it. A new setting of a skin belongs there, not into a file of its own. If it cannot be read, `save()` does nothing, otherwise all other settings would be lost. `Snap.lua` creates it empty, because a missing include is logged as an error by every skin.

## Settings window

- `Settings\Settings.ini` opens with the context menu of every skin (`ContextTitle` in `Snap.inc`). Options for the user belong there, not into the context menu. Only actions such as `Update now` stay in the menu of a skin, beginning with `ContextTitle2`.
- `Settings.lua` saves changed values in `UserSettings.inc`, which `Variables.inc` includes in its last line, so they win. A value that is the same as in `Variables.inc` is removed from the file. To change a default, edit `Variables.inc`.
- A new setting is a line in `GENERAL` or `LIMITS`, a new skin or part a line in `SKINS` (`Settings.lua`). `skins` are the folders that are refreshed 0.9 seconds after the last click, only these, because a refresh clears the graphs.
- `DetailsBackgroundStyle` is always written together with `BackgroundStyle` and below it (the names are sorted), because `#BackgroundStyle#` was already replaced in `Variables.inc`.
- The meters are a pool (`Pool.inc`, `BOXES` and `TEXTS` in `Settings.lua`), every page takes as many as it needs. Clicks and the mouse wheel are found by the name of the box.
- The title line shows the installed version, `Version.lua` reads it from `[Metadata]` of `Settings.ini`. `measureLatest` asks the GitHub API once when the window opens, only `releases/latest`, so pre-releases are never offered. The update button only opens the page of the release, nothing is downloaded.
- `Version= 1.0` of the repository is not a version like `1.2.3`, so a working copy shows `Development version` and does not ask GitHub (the tests neither). To test it, use a copy of the skins with another version in `Settings.ini`.
- Which skins are loaded is read from `Rainmeter.ini` (`Active=` is the number of the `.ini` file in its folder, so the order of `layouts` matters).
- After the folder was added, Rainmeter needs `!RefreshApp` (tray icon > Refresh all) before the window can open.

## Font

- All texts use `#Font#`, only icons use `Segoe MDL2 Assets`. The user chooses it in the settings window (`FONTS` in `Settings.lua`), the default is Bahnschrift.
- A new text has to fit in every font of the list. `Inter` is the widest, check it with that. In the details windows a value next to a long label has `X=5R` instead of a fixed position.
- Bahnschrift sits higher in its line than the other fonts. `FontShift` (texts aligned at the top, i.e. the titles) and `FontShiftCenter` (`StringAlign=...Center`) in `Variables.inc` move the texts down, in pixels per point. The settings window saves them with the font (`FONT_SHIFT`), they are 0 for all other fonts.
- So every `FontSize=9` of a String meter or style is followed by `TransformationMatrix=1;0;0;1;0;(9 * #FontShiftCenter#)` with the same number. It only moves the drawing, not `X`, `Y` and the size. Icons (`Segoe MDL2 Assets`) are not moved, TextEdit meters use `Y` instead, because of their cursor.
- Only Regular is used. A new font needs its file in `@Resources\Fonts`, its license in `licenses`, a line in `FONTS`, one in `docs/customization.md` and one in `licenses/README.md`.

## Styles

- `@Resources\Styles.inc` has the styles all skins share: texts, title, rows, rings, bars and program lists. Every skin includes it in `[Variables]` and combines them, e.g. `MeterStyle=styleText | styleValue`, the last one wins. The details windows have their own ones in `Details.inc`.
- A skin only has styles for what is special to it, on top of the shared ones. They need other names, otherwise Rainmeter mixes both (`Static` finds that).
- No `Group` and no `Y` in the shared styles: `Stack.lua` only reads the file of the skin.
- Rings, bars and texts that turn yellow or red are listed in `Colors` of `measureColors` (`@Resources\Colors.lua`: meter, option, measure, both limits, normal color). It comes after the measures it uses. Skins with a script of their own use `H.level()`. Do not use `IfCondition` for colors.

## Helpers for scripts

- `@Resources\Helpers.lua` has everything several scripts need: `set()` (only sends changes), `var()`, `value()`, formats, `level()` for the colors of limits, lowest and highest values, `hardware()` and `rainmeterIni()`. Look there before writing a function of your own. Scripts call it `H`, `Details.lua` adds its functions to it and calls it `D`.
- Modules such as `Cores.lua`, `GPU.lua`, `Board.lua` and `SSDdash\Shared.lua` get it as a parameter (`H`), so they work in a skin and in a details window.

## Update rate

- All skins use `Update=#SkinUpdate#` from `Variables.inc` (exception: `NOTESdash` has `Update=-1`, it only changes on input). Do not set a rate in a skin and do not go below 1000 ms. Slow down expensive measures with `UpdateDivider` (or `UpdateRate` for WebParser and PingPlugin).

## Size of the skins

- The size of a skin is the zoom of Rainmeter 5 (context menu > Settings > Zoom, saved in `Rainmeter.ini`). The skins have no size option of their own, all positions are plain values for 100 %.
- `#CURRENTCONFIGWIDTH#` and `SKIN:GetW()` are without zoom, `[$SkinZoomedW]` is the real width on the screen (needed to place the details window next to the skin).
- Bar and Image meters must not have `AntiAlias=1`. Without it Rainmeter puts their edges on whole pixels at every zoom, with it they get blurry.
- `Fan<n>Area` in `COOLINGdash` is invisible and only carries the tooltip for the name, value and bar of a fan.

## Background

- `@Resources\Background\Background.inc` has the meter `[Background]` and the FrostedGlass measure of all skins and details windows. A skin only sets `BackgroundWidth` and `BackgroundHeight` and includes it in `[Variables]`, before other files with meters, because the background has to be drawn first. Scripts change the size with `!SetVariable BackgroundHeight`, not with options of the meter.
- The look is `BackgroundStyle` in `Variables.inc` (`DetailsBackgroundStyle` for the details windows), the name of a file in `@Resources\Background\Styles`. A style only has the options that differ from `Background.inc`, they overwrite the ones there. An unknown name looks like `Acrylic`.
- The styles need FrostedGlass 1.2.0 (fork of KazukiGames82). A style without blur uses `Type=None` or `Type=Backdrop`, not the command `DisableBlur`, which also removes the round corners since 1.1.4. Version 1.1.3 ignores `Corner` with `Type=None` and does not know `Backdrop`.
- The DLLs of 1.2.0 are debug builds of the author (2 MB, no other files needed). The source of the main branch is newer than the release and differs, read the commits of December 2024 for 1.2.0.
- The rounded corners and the thin line come from Windows (`Corner=Round`), they have the same size at every zoom.
- `BackgroundCorners` is the name of a file in `@Resources\Background\Corners` (`Round`, `Soft`, `Small`, `Square`), `BackgroundBorder` the `Border` option of the plugin for `Square`. With round corners Windows ignores `Border` and always draws the line on all sides. The settings window shows both as one row.
- `BackgroundLine` (0 = hidden) and `BackgroundLineColor` (empty = color of Windows): Windows uses them only for round corners. For square ones `Border.lua` turns the border of Windows off and colors the meters `BackgroundLine<Side>` in `Square.inc`, without a shadow. `Outline` always shows a line.
- A script that changes the size and does not update all meters has to update the group `BackgroundLines` together with `[Background]`.
- The Mica types of the plugin are left out on purpose: skins never have the focus, so Windows only draws a plain gray area, also with `MicaOnFocus=1`.
- Windows only draws `Border` with a blurred (`Acrylic`) or an opaque background (`Backdrop`). So `Solid` and `Gradient` use `Type=Backdrop`, which their color covers. With square corners `Clear` only has a line with a color, `Outline` stays round without one, `None` never has a line.
- `Border=Bottom` alone shows nothing without a color, that comes from Windows (all other combinations work). The settings window has a hint for it.
- The settings window itself always has `Solid` and `Round` with the line of Windows.

## Graphs

- All history graphs are drawn by `@Resources\Graph\Graph.lua` with Shape meters: the ones of the skins, the small ones behind the values of `CPUdash` and `GPUdash`, and all of the details windows. Do not use Line or Histogram meters for a new one. Its options (`Graph`, `GraphScale`, `GraphLimits`, `GraphColor`) are described at the top of the file, a meter lower than 24 pixels gets the calmer look for a graph behind a text.
- A skin lists its graphs in `measureGraphs` (`Skin.lua`), which has to be its last measure. A details window lists them in the option `Graphs` of `measureDetails`, `Details.lua` draws them only while the window is visible. `Core<1-32>Graph` stands for 32 meters.
- The history is in the script, one value per update and pixel. Updating a graph meter does not add a point.
- A point of a curve is the average of 4 values, but a short peak keeps its height (`SPIKE`). `Classic` shows every single value.
- A new style is a line in `STYLES` (`Graph.lua`) and one in `GRAPHS` (`Settings.lua`), with a `Preview<n>` in `Pool.inc`. The settings window changes the style without a refresh (`G.style()`), only new colors need one because of the labels.
- `GraphColor1` and `GraphColor2` are also the colors of the labels, of down and up in `NETWORKdash` and of read and write in `SSDdash`. Do not write these colors into a skin. New colors in `GRAPH_COLORS` should stay different for color-blind people, both the normal and the `High` ones.
- A graph with `Y=0` is not drawn, because hidden parts are moved to the top.
- In a gradient of a Shape meter 270 is from top to bottom, and it covers only the height of the shape. So the colors at its ends are calculated from the highest and lowest value.
- Shapes and paths have to be set as options before the meter is updated. For tests: a skin that is covered keeps its old picture, see Snapping.

## Parts that can be hidden

- Parts of a skin are shown or hidden in the settings window, without a refresh. A hidden part is saved in `UserSettings.inc` as `<Skin>Show<Part>=0`, everything that is not in this file is visible. The details windows always show everything. `MUSICdash`, `NOTESdash` and `BATTERYdash` have no such parts.
- `@Resources\Parts\Parts.lua` reads and saves this file for all scripts.
- `GPUdash`, `RAMdash`, `NETdash`, `DATEdash` and `WEATHERdash` only list their parts in `measureParts` (`@Resources\Parts\Stack.lua`): name, upper and lower edge. The name is the one in `UserSettings.inc` and the group of the meters. Their `Y` has to be a plain number, in the meter or in its style. A new meter in a part only needs the group.
- `CPUdash`, `COOLINGdash` and `SSDdash` place their meters in their own script (`Toggle()`).
- The background needs an alpha of at least 1 (`0,0,0,1`), also in a new style. With 0 clicks go through the skin and it has no context menu there.
- Hidden meters keep the skin large, so the scripts move them to the top. This needs `DynamicWindowSize=1`.
- `SSDdash`: with a hidden activity line a problem of a drive is shown instead of the free space.

## Snapping with a fixed distance

- `@Resources\Snap\Snap.inc` and `Snap.lua` keep the distance `SnapGap` (`Variables.inc`) between all skins and to the screen edges. A new skin includes `Snap.inc` at the end of `[Variables]`. The details windows do not take part.
- A skin that was dropped within 40 pixels of a matching place moves there. If its height changes, the skins below that are at most `SnapGap` away follow.
- The switch in the settings window applies to all skins, it is saved as `Snap=0` in `UserSettings.inc`. Without it snapping is on.
- Rainmeter has no action for the end of a move. It writes the position to `Rainmeter.ini` when the mouse button is released, `Snap.lua` waits for that. Do not move a skin while its position is not saved, the user may still hold it.
- `SKIN:MoveWindow()` does not save the position and is changed by "Snap to edges" of Rainmeter, even next to hidden windows. Always use `move()` in `Snap.lua`.
- `[Rainmeter]` of `Snap.inc` sets `Group`, `MouseOverAction` and `MouseLeaveAction` of the skin, do not set them in a skin.
- Rainmeter 5 does not draw skins that are completely covered by another window. Their size only changes when they become visible, keep that in mind for tests.

## LibreHardwareMonitor specifics

- The only source of temperatures, clocks, power and fans. Needs its web server running (port 8085), no plugin. HWiNFO was removed, because its sensor IDs are different on every PC.
- `@Resources\Sensors\LibreHardwareMonitor\Sensors.inc` is the only download of `data.json`. A skin sets `SensorScript` (measure whose script has `ReadSensors()` and `Offline()`) and `SensorRate` before it includes it. `GPU.inc` and `RAM.inc` also have the measures of their skins. Rainmeter merges them with the section of the same name in the skin, ranges, `IfCondition`s and meters stay there.
- All sensors are found by their name, never by an ID of this PC. Every skin has its own asynchronous download of `data.json`, the details windows have none (see there), `H.hardware()` in `Helpers.lua` reads it and converts the units (sizes to MB, Fahrenheit to Celsius).
- `GPU.lua` finds the graphics cards and their sensors for `GPUdash` and `COOLINGdash`. `SENSORS` has the names of NVIDIA, AMD and Intel in the order they are tried. The card with the most memory comes first, or the one in `GPUName`.
- `Board.lua` reads the mainboard for `COOLINGdash` and `CPUdash`. Boards LibreHardwareMonitor only numbers can get names in `BOARDS`, by the name of the board in `data.json`. They only replace names like `Fan #1`, `BoardTempNames` and `BoardFanNames` of the user replace all. A second chip keeps its own names.
- The names come from the source of LibreHardwareMonitor (`AmdGpu.cs`, `NvidiaGpu.cs`, `Intel*Gpu.cs`, `SuperIOHardware.cs`). Its main branch renames `smalldata` to `data`, so do not use the IDs of sizes. Only NVIDIA and the board of this PC were tested with real hardware.
- `GPU.inc` and `RAM.inc` set the script (`GPUdash.lua`, `RAMdash.lua`) that writes the values into the measures. A new measure of the GPU needs an entry in `MEASURES`.
- The download finishes after the update that started it, so the values are shown one update later.
- A download may finish after LibreHardwareMonitor was closed, then the old values would stay. `Sensors.inc` checks this before it calls `ReadSensors()`, the scripts do not have to.
- Nothing is downloaded while LibreHardwareMonitor does not run. If it stops, all values go to `-` or 0 and come back by themselves. A sensor that does not exist is shown as `-` or hidden.
- Do not go back to the LibreMeter plugin: it requests every sensor synchronously on Rainmeter's main thread, an unknown ID blocks Rainmeter for 100 s.
- The number in drive IDs is the Windows disk number and can change when drives are added or removed.
- There are no drive warning/failure sensors.

## CPUdash specifics

- One skin for every CPU. `Topology.ps1` asks Windows for the cores, their threads and their efficiency class (P- or E-core). It runs once, the result is saved in `CPUdash\Cores.txt` (in `.gitignore`) and read again after a change of the CPU or the number of threads. To simulate another CPU, edit this file and refresh the skin. If PowerShell is blocked, every thread is shown as a core.
- `Cores.lua` and `CoreMeasures.inc` are shared by the skin and its details window: assignment of the threads, sensor values by name (Intel: `P-Core #1`, `E-Core #1`, `CPU Core #1`, AMD: `Core #1`). `CPUdash.lua` and `CPUdetails.lua` place the cores and set the height.
- There are 32 places for cores, hidden if not used. For more extend `CoreMeasures.inc`, `CoreTiles.inc`, `CPUdetails.ini` and `PLACES` in `Cores.lua`. Hidden meters must not stick out to the right, they would enlarge the skin.
- P-cores (`P1`) or the cores of a CPU with only one kind (`C1`) get large tiles, if there are more than 16 small ones. E-cores (`E1`) always get small tiles.
- Without a temperature per core (many AMD CPUs) the skin shows the one of the whole CPU instead.
- The load comes from Rainmeter's built-in `Measure=CPU` (`Processor` = number of the thread, starts with 1). A core shows its busier thread. Only clock, temperature, power, voltage and fans come from LibreHardwareMonitor.
- Pump and fan come from `Board.lua`: the ones in `LHM-MOBO-PUMP-Fan` and `LHM-MOBO-SYS1-Fan` or, if these are empty, the first running pump and the CPU fan (or the first other fan that runs).
- Some mainboards count twice the speed of the pump (4610 instead of 2305 rpm in iCUE). `PumpRpmFactor` corrects it, the default is 1. On this PC it is set in `UserSettings.inc`, together with the IDs of pump and fan and `iCUELogFolder`.
- `CPU-PowerLimit` in `Variables.inc` has to be adjusted for another CPU.

## Details windows (`<dash>\Details`)

- `CPUdash.ini`, `GPUdash.ini`, `RAMdash.ini`, `NETdash.ini`, `COOLINGdash.ini` and all `SSDdash` skins load a skin of their own hidden (`OnRefreshAction`). It keeps running while hidden, so that graphs and highest values are complete when it opens. If it is already loaded, Rainmeter logs a harmless "is already active" warning.
- Everything the windows have in common is in `@Resources\Details`: `Details.inc` (options of the window, background, styles, footer), `Details.lua` (show, hide, place, zoom, table rows, footer) and `Send.lua`. A window only has its measures, its meters and a script with `show()` and `Update()`.
- The info button is `@Resources\Details\Button.inc`, the skin sets `InfoConfig` and includes it after its title. Its place and size are variables in `Styles.inc`, only `SSDdash` overwrites them.
- The info button calls `D.toggle()`, `OnUnfocusAction` of the dash and of the window call `D.unfocus()` after a short delay, because a click on the window takes the focus from the dash before the click arrives. Do not use `!ToggleFade` directly, the script has to know whether the window is visible.
- Every skin sends its values to the window (`Send.lua` calls `Receive()` there, only while the window is loaded), so the sensors are downloaded, the FRITZ!Box is asked and the drives are searched only once. A window only measures what Windows itself knows, e.g. the load and the programs. Scripts cannot share variables, every script has its own Lua state. These windows report to their skin when they are loaded and closed (`Details(true)` in `OnRefreshAction`, `Details(false)` in `OnCloseAction`), otherwise the skin would log a warning at every update.
- The size is the zoom of Rainmeter, the mouse wheel changes it for all windows (group `FrostDetails`) without a refresh (a refresh would clear graphs and highest values). A window that does not fit on the screen opens smaller and gets its size back on a larger one. `$MouseX$`, `SKIN:GetW()` and all positions in the skin are without zoom, only the size on the screen has to be multiplied.
- The pin (`D.pin()`) keeps a window open and makes it draggable. Closing the window removes the pin.
- The windows only have mouse actions for the whole skin, `D.click()` finds the buttons by position.
- Graphs of speeds use `GraphScale=Auto`, their height only shows the course. All other graphs have a fixed range.
- `Default...` options in `[Rainmeter]` only apply when Rainmeter loads the skin for the first time.

## GPUdash specifics

- `measureGPUusage` is the share of time the GPU is busy at its current clock (same as `nvidia-smi`), so 30 % at an idle clock of 210 MHz is normal. `measureGPU3D` is the 3D engine load as Windows counts it.
- `GPUdash.lua` fills the skin, a value without a sensor is shown as `-`.
- Only NVIDIA cards know their share of the power limit (`GPU Power`), the limit for the graph is calculated from it. For other cards the percentage is only shown with `GPU0-PowerLimit`. A value of the user wins, 0 = from the sensors.

## NETdash specifics

- Live data of the whole internet connection comes from the FRITZ!Box (default gateway, port 49000, UPnP IGD, no login). RunCommand starts `curl.exe` with the option files in `@Resources\FritzBox\`, `NETdash.lua` parses the answers and writes them to the measures with `!SetOption`.
- The sync speed is the 100 % mark of rings and graph. Without a FRITZ!Box answer the skin falls back to this PC and the highest speed seen.
- DSL details such as attenuation or SNR need a FRITZ!Box login (TR-064 answers 401) and are left out on purpose.
- WebParser cannot send the POST requests the FRITZ!Box needs.
- `NetIn`/`NetOut` return the amount per update, not per second. Always divide by `#SkinUpdate# / 1000`.
- Use `AutoScale=2` for bit rates in String meters, `AutoScale=1` divides by 1024.

## RAMdash specifics

- The skin shows the hottest module, without a sensor the line is hidden. The graph of the details window has two lines, with more than two modules each is the hottest of one half.
- Rainmeter's `SwapMemory` measure returns the commit charge (limit = RAM + page file), not the page file usage. The real page file usage comes from the UsageMonitor plugin (`Paging File` / `% Usage`).
- Every line of a graph uses the range of its own measure. Only put measures with the same unit and range (e.g. percent) into one graph.
- UsageMonitor (Rainmeter 4.5) crashes Rainmeter on non-English Windows if it cannot read the `Perflib` registry keys. This happens when Rainmeter is started from a restricted shell (e.g. an AI agent's), not in normal use.

## SSDdash specifics

- `SSDdash_wide.ini` (circles side by side), `SSDdash_wide_tiles.ini` (tiles, three columns) and `SSDdash.ini` (tiles, one column) only set the layout. The positions are in `Circles.inc` and `Tiles.inc`, everything else is in `SSDdash\Drives.inc` and `SSDdash\Drives.lua`.
- The circle is the used space, the thin ring in it the activity on a square root scale (25 % fills half of it). A drive lights up from 3 % activity or 3 MB/s (`BUSY_PERCENT`, `BUSY_RATE`), so the constant small writes of Windows do not light up C:. The colors are `GraphColor1` = reading, `GraphColor2` = writing. `Drives.lua` sends brightness and color to the details window, so both light up alike.
- `Drives.inc` has 12 places. `Drives.lua` searches the fixed drives every 10 updates, assigns them to the places and hides the rest. For more places extend `DriveMeasures.inc`, `Drives.inc`, `SSDdetails.ini` and `places` in `SSDdash\Shared.lua`.
- `SSDdash\Shared.lua` has what the skin and the details window have in common: number of places, limits, brightness and the measures of a place.
- `DriveMeasures.inc` has the measures of all places, the skin and the details window include it. Layout and options of the meters are in the styles (`styleCard...` in `SSDdetails.ini`), `X` and `Y` are relative to the previous meter.
- Space, activity, read and write come from Windows per drive letter (UsageMonitor, `LogicalDisk`). Activity is 100 minus `% Idle Time`, because `% Disk Time` exceeds 100 with parallel requests.
- Only temperature and life come from LibreHardwareMonitor. All values are read from one `data.json` download, the disk number comes from the `PhysicalDisk` instance name (`3 C: E:`).
- UsageMonitor returns an empty name for an instance whose value is 0.

## COOLINGdash specifics

- `Cooling.lua` reads all fans and temperatures from one `data.json` download, fills the skin and sends everything to the details window. The title is sent to the window, too.
- A circle shows the sensor of its area that is closest to its limit: empty at 20 °C, full at the red limit. The limits are in `Variables.inc`. An area without a sensor has no circle.
- CPU sensors of the mainboard are left out. Sensors whose meaning nobody knows (`Temperature #3`, `AUXTIN`) often show nonsense, they are only in the details window, without limits and warnings.
- Mainboard fans appear once they have been running. The ones in `LHM-MOBO-PUMP-Fan` and `LHM-MOBO-SYS1-Fan` are always shown. A mainboard fan at 0 rpm counts as stopped (red), unless its control is at 0 % too. GPU fans are allowed to stop.
- LibreHardwareMonitor cannot read the Corsair H150i (radiator fans, coolant temperature), only iCUE can. `Cooling.lua` takes them from the end of the newest sensor log of iCUE (`iCUELogFolder`, empty by default, FileView finds it). Logging has to be started in iCUE. A log that does not grow is ignored. Column names are in the language of iCUE, so the unit (`RPM`, `C`) decides, the pump column is skipped.
- Fans with the same `group` (radiator, GPU) share one line in the skin, the details window shows each of them.

## BATTERYdash specifics

- `Battery.lua` starts `Battery.ps1` (RunCommand) every `BatteryCheckRate` updates and fills the skin. The script prints one line per device, the format is described at its top. A new source only has to print such lines, a new kind of device needs a sign in `ICONS`.
- Logitech: the local WebSocket of G HUB (`ws://127.0.0.1:9010`, sub-protocol `json`, header `Origin: file://`, `GET /devices/list` and `/battery/<id>/state`). It is not documented and may change with an update of G HUB. If G HUB does not answer, its devices stay in the skin in gray with their last values.
- Steam Controller (2026, USB `28DE:1302`-`1305`): it cannot be asked for its battery, it sends HID report `0x43` every 3.5 seconds, also while Steam is running. The script therefore waits up to 4.5 seconds, but only 1.5 seconds for a place of the puck that sends nothing. The format comes from `SDL_hidapi_steam_triton.c` of SDL. Only the puck (`1304`) was tested, not cable and Bluetooth.
- Xbox controller: XInput, only four steps instead of percent. Not tested with a real controller.
- Controllers are only shown while they are connected. There are 8 places in the skin (`PLACES`).
- A place always has the same size, the skin gets narrower or wider with the number of devices (four per row). Nothing may stick out to the right of a skin with one device (120), also no hidden meter.
- To test other states, let `Battery.ps1` print made-up lines and choose `Update now` in the context menu.

## MUSICdash specifics

- `Measure=NowPlaying` with `PlayerName=Windows` reads the media controls of Windows (Spotify, browsers and others). Windows selects the program if several are playing. Which buttons work depends on the player.
- It is a small widget on purpose: cover, title, artist, three buttons and progress. No volume, shuffle, repeat or address field.
- `measureLook` decides what is visible (nothing, playing, paused). Position and progress are hidden if the player has no duration (live streams).
- The icons are shapes, so they are sharp at every zoom. Their color is the option `Look`, the mouse actions change it.
- After a jump the position stays wrong until the player reports the new one to Windows.

## DATEdash specifics

- `Week.lua` fills the week (Monday to Sunday), the ISO calendar week and the highlight of the current day, only when the day changes. Its value is the part of the day that is over (`DayBar`).
- Days are calculated at noon (`os.time` with `hour = 12`), otherwise they are wrong when daylight saving time starts or ends.

## NOTESdash specifics

- Every page has its own measure (`measureNote<n>`) and text field (`Note<n>`), only the field of the displayed page is visible (variable `Page`). `NotesHeight` in `Variables.inc` is the height of the skin.
- `Meter=TextEdit` needs `AccurateText=1`. The note is loaded as `InitialText=[measureNote<n>]`. Do not use `!TextEdit:SetText` for it, that replaces everything in the note that looks like a variable (`[Background:X]`).

## WEATHERdash specifics

- Data comes from Open-Meteo.com (no key, private use only, CC BY 4.0, so keep the name of the source in the skin). The old feed wxdata.weather.com was switched off in 2020.
- `Weather.lua` controls everything: it sets the addresses, starts the downloads (every 15 minutes, after an error every minute), reads the JSON text and fills the meters. The WebParser measures never download by themselves (`UpdateDivider=-1`, `Disabled=1`).
- The place is chosen in the skin with a click on its name and saved in `UserSettings.inc` (`WeatherPlace`, `WeatherLatitude`, `WeatherLongitude`). The button in the settings window opens the same search. Use Berlin for tests.
- Open-Meteo knows only a few German postal codes, so five digits are looked up at zippopotam.us first (no key). For many cities (`53111` Bonn) its coordinates are shifted: the latitude is in `longitude` and the longitude is missing. Then the name is searched at Open-Meteo and the first place with the same latitude is taken. Postal codes that are unknown there go to Open-Meteo as before.
- Weather codes are WMO codes, `CODES` in `Weather.lua` assigns text and icon. The icons are SVG files in `WEATHERdash\Icons`, `Meter=SVG` supports only simple shapes (no text, filters or masks).

## Tests

- `scripts\test.ps1` runs all groups in about 40 seconds, `scripts\test.ps1 Static, Lua` only some. Run it after every change. It has to work in Windows PowerShell 5.1 and PowerShell 7. `tests` is not part of the package.
- `Static` (`tests\Static.ps1`): encoding, sections and options that exist twice, includes, variables, metadata, private files, links of the documentation. Styles, measures and variables are looked up per skin with its includes, and every `.inc` file has to be included by a skin. Numbered copies (`Core1` to `Core32`) have to be the same except for their number, `X` and `Y`, differences on purpose are in `$unequal`. A style must not exist in two files of a skin.
- `Lua` (`tests\lua`): results of the scripts. Every `*.test.lua` is found by itself, `Run.lua` describes `T`, `Skin.lua` is a skin that only remembers bangs, `Data.lua` has the answers of the services. Copy their format from a real answer, with made-up values. A new calculation or a fixed bug gets a test.
- `Load` (`tests\load`): loads all skins twice with different styles, opens the details windows, toggles all parts and opens all pages of the settings window. At the end it closes only the details windows, nothing may be sent to them any more. Every `ERRO` and `WARN` in the log counts. New skins and parts are found by themselves, a new page of the settings window needs a line in `PAGES` (`Test.lua`).
- `Lua` and `Load` run in a second, hidden Rainmeter with a copy of the skins in the temp folder (`tests\Rainmeter.ps1`). Never use `Rainmeter.exe !Bang` in tests, it could reach the Rainmeter of the user.
- `scripts\compare.ps1 [<commit>] [<skin>]` shows which options of the meters and measures differ from `main` (default) or a commit, with includes, styles, `@Inherit` and variables resolved. Run it after every change that should not be visible, such as moving options into a style or an include: it has to find nothing.
- Not tested: the look, values of real sensors and devices, downloads of the weather.
- `.github\workflows\test.yml` runs them for every pull request, on `main` and before a release. The version of Rainmeter and its checksum are set there.

## Releases

- `scripts\release.ps1 major|minor|patch|<version>` checks `main`, sets the tag `v<version>` and pushes it. The tag starts `.github\workflows\release.yml`, which runs the tests and `scripts\build.ps1` and publishes the release. Never set a tag or run the release script without being asked, `-DryRun` only checks.
- `build.ps1` packs the files tracked by git. Files that are only for development belong into `$exclude`. It has to work in Windows PowerShell 5.1 and PowerShell 7.
- `Version=` in `[Metadata]` is only set in the package, do not change it in the skins. Every `.ini` needs this line. The check for updates needs the tag `v<version>`.
- The package has `MergeSkins=1`, otherwise an update would remove the notes and `UserSettings.inc`. So files that were removed from the repository stay in existing installations, and `Variables.inc` is always replaced.
- The DLLs in `@Resources\RedistrutablePlugin` go to `Plugins\` of the package. A new plugin needs both versions there (32 and 64 bit). Rainmeter only replaces an installed plugin with a newer one.
- Do not install the package on the PC with this repository in its `Skins` folder, it would overwrite the working files.

## File encoding

- All text files are UTF-8 without BOM with CRLF line endings. This needs Rainmeter 5, version 4.5 shows a `°` in such a file as `Â°`. `!WriteKeyValue` keeps the encoding.
- The Lua scripts are plain ASCII and are no Unicode scripts, they write the degree sign as `\176`. A `°` in a script would be shown wrong.
- Exception: `NOTESdash\Notes.lua`, `WEATHERdash\Weather.lua` and `Settings\Settings.lua` have a UTF-8 BOM. Only then Rainmeter treats a script as Unicode, without it umlauts and emojis in the note or in the name of the place get lost.

## Removing skins

- Rainmeter saves the active skin of a folder as its position in the folder (`Active=4`). After an `.ini` was added or removed, unload and load the skin again (`!DeactivateConfig`, `!ActivateConfig`), otherwise it may not start with Rainmeter.

## License

- Own work is CC BY-NC-SA 4.0 (`LICENSE`), a new skin gets `Name=FrostDash`, `Author= borsTiHD` and `License= CC BY-NC-SA 4.0` in `[Metadata]`. The MIT notice of the original in `licenses` has to stay, also the credit to FluentDash by maze404 in `Information=` of every skin, at the bottom of the settings window and at the top of `readme.md`. Name parts of others in `licenses/README.md`, which is part of the package.
- `SF-Pro*` in `@Resources\Fonts` belongs to Apple and is in `.gitignore`, never commit it. Only add fonts with a license that allows passing them on.

## Conventions

- Options that several measures share go into a section of their own (`@Inherit`), those of meters into a style (`MeterStyle`). A meter with `@Inherit` ignores its `MeterStyle`, so do not mix them.
- `Plugin=UsageMonitor` has to stay in every measure. Rainmeter 5 has this plugin built in, but if the option is inherited it looks for a file `UsageMonitor.dll` and the measure stays empty.
- Use single line conventional commit messages in englisch if asked