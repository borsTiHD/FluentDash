;The desktop without blur, darkened with BackgroundColor

[Background]
SolidColor=#BackgroundColor#,170

[FrostedGlass]
;Not Type=None, the plugin would ignore Corner and keep the corners of the previous style
OnUpdateAction=[!CommandMeasure FrostedGlass "DisableBlur"]
