# Customization

[Start page](../readme.md) · [Skins](skins.md) · **Customization** · [Setup](setup.md)

[Settings window](#settings-window) · [Smaller skins](#smaller-skins) · [Background](#background) · [Border](#border) · [Graphs](#graphs) · [Font](#font) · [Size](#size) · [Arranging](#arranging) · [Editing the files](#editing-the-files)

## Settings window

Right-click any skin and choose `FrostDash settings`. Changes are visible at once. The top line shows your version and [new releases](setup.md#updates).

![Settings window, page Skins](images/settings-skins.webp)

<details><summary>The other pages: Background, Graphs, General and Limits</summary>

![Settings window, page Background](images/settings-background.webp)
![Settings window, page Graphs](images/settings-graphs.webp)
![Settings window, page General](images/settings-general.webp)
![Settings window, page Limits](images/settings-limits.webp)

</details>

If the menu entry does nothing, choose Refresh all in the menu of the Rainmeter tray icon once.

## Smaller skins

Parts of most skins can be hidden on the page `Skins`, e.g. the graph, the top programs or the forecast. The details windows always show everything.

![Skins with hidden parts](images/compact.webp)

## Background

The page `Background` sets the background of all skins. The details windows can have another one.

![The background styles](images/backgrounds.webp)

| Style | |
| --- | --- |
| `Acrylic` | blurred desktop (default) |
| `Tinted` | blurred and darkened, easier to read on a bright desktop |
| `Clear` | darkened, no blur |
| `Solid` | one color |
| `Gradient` | two colors |
| `Outline` | only a thin line |
| `None` | nothing |

`Tinted`, `Clear`, `Solid` and `Gradient` use the color that you choose on the same page.

## Border

![Corners and lines](images/borders.webp)

- `Round`, `Soft` (smaller shadow) and `Small` (slightly round) always have a thin line and a shadow on all sides.
- The other buttons give square corners with the line on all, none or some of the sides.
- `Line` hides the line or changes its color. Square corners have no shadow with a color, and `Clear` and `Outline` need a color to show single sides.

## Graphs

The page `Graphs` changes all graphs at once, their history is kept.

![The graph styles](images/graph-styles.webp)

| Style | |
| --- | --- |
| `Area` | curves with a filled area and a point at the current value (default) |
| `Line` | only the glowing curves |
| `Bars` | columns, a second value is a curve |
| `Classic` | thin lines with every single value |

There are eight color pairs. The graphs of cores and temperatures are green, yellow or red instead, depending on your limits.

![The graph colors](images/graph-colors.webp)

## Font

The page `General` changes the font of all skins.

![The fonts](images/fonts.webp)

- `Bahnschrift` (default): part of Windows 10 and 11
- `Segoe UI`: Segoe UI Variable, part of Windows 11, missing in Windows 10
- `Inter`, `Inter Display`, `Figtree`: included, you do not have to install them
- `SF Pro`: only listed if you put `SF-Pro-Display-Regular.otf` into `@Resources/Fonts` yourself. Apple does not allow passing it on, so it is not included

## Size

The skins use the zoom of Rainmeter 5: hold Ctrl+Alt, click the skin and drag an edge, or use its context menu (Settings > Zoom). The mouse wheel changes the size of all details windows.

## Arranging

Skins keep a fixed distance: drop a skin near another one or near the edge of the screen and it moves to the right place. If a skin gets smaller or larger, the skins right below it follow. The page `General` changes the distance or turns it off, so that you can place the skins freely.

## Editing the files

Everything you set is saved in `UserSettings.inc` in the folder of FrostDash. Its values replace the ones in `Variables.inc`, where every option is explained. An update replaces `Variables.inc`, so put your own values into `UserSettings.inc`, below `[Variables]`. Then choose Refresh all in the menu of the tray icon.

- **Background:** `BackgroundStyle`, `DetailsBackgroundStyle`, `BackgroundColor`, `BackgroundColor2`. For a style of your own, copy a file in `@Resources/Background/Styles` and use its name as `BackgroundStyle`.
- **Border:** `BackgroundCorners`, `BackgroundBorder`, `BackgroundLine`, `BackgroundLineColor`
- **Graph colors:** `GraphColor1`, `GraphColor2` and their `High` variants for high values
- **Font:** any installed font as `Font`, with `FontShift` and `FontShiftCenter` set to 0
