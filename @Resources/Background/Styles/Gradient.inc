;From BackgroundColor to BackgroundColor2

[Background]
SolidColor=#BackgroundColor#
SolidColor2=#BackgroundColor2#
GradientAngle=45

[FrostedGlass]
;Not Type=None, the plugin would ignore Corner and keep the corners of the previous style
;With square corners the blur stays on, the color covers it (see Corners\Square.inc)
OnUpdateAction=#HideBlur#
