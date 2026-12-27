;Size of the skins (SkinZoom in Variables.inc). All positions and sizes in the skins are written for zoom 1.
;TransformationMatrix enlarges a meter when it is drawn, but its tooltip and mouse actions stay where they were. Therefore:
; - String, Roundline and Shape meters use this style.
; - Bar, Histogram, Line and Image meters and everything with a tooltip or mouse action do not use it, their numbers are
;   multiplied with SkinZoom. This also keeps bars and graphs sharp.

[styleZoom]
TransformationMatrix=#SkinZoom#;0;0;#SkinZoom#;0;0
