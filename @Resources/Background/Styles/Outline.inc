;Only the thin line around the skin

[FrostedGlass]
;Square corners would have no line without blur
Corner=Round
;Not Type=None, the plugin would ignore Corner and keep the corners of the previous style
OnUpdateAction=[!CommandMeasure FrostedGlass "DisableBlur"]
