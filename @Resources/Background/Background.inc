;Background of all skins and details windows. A skin sets BackgroundWidth and BackgroundHeight before it includes this file,
;scripts change them with !SetVariable. The look is a file in Styles, chosen with BackgroundStyle in Variables.inc.
;A style only has the options that differ from the ones below (these are the style Acrylic).

[Background]
;Sets the size of the skin
Meter=Image
;The alpha must not be 0, otherwise clicks go through the skin
SolidColor=0,0,0,1
W=#BackgroundWidth#
H=#BackgroundHeight#
DynamicVariables=1

[FrostedGlass]
Measure=Plugin
Plugin=FrostedGlass
;Types: Acrylic = blur, Backdrop = opaque without blur, None. All of them can have round corners
Type=Acrylic
;Acrylic needs a color that is not completely transparent
Backdrop=0,0,0,1
;Line of round corners, without a color it is the one of Windows
BorderVisible=#BackgroundLine#
BorderColor=#BackgroundLineColor#
UpdateDivider=-1

[Variables]
;Corners and border, before the style, because Outline and None have their own
@IncludeCorners=#@#Background\Corners\#BackgroundCorners#.inc
@IncludeStyle=#@#Background\Styles\#BackgroundStyle#.inc
