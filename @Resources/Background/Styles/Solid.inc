;Only BackgroundColor

[Background]
SolidColor=#BackgroundColor#

[FrostedGlass]
;Not Type=None, the plugin would ignore Corner and keep the corners of the previous style
OnUpdateAction=[!CommandMeasure FrostedGlass "DisableBlur"]
