;The desktop without blur, darkened with BackgroundColor. Without blur there is no border at square corners

[Background]
SolidColor=#BackgroundColor#,170

[FrostedGlass]
;Not Type=None, the plugin would ignore Corner and keep the corners of the previous style
OnUpdateAction=[!CommandMeasure FrostedGlass "DisableBlur"]
