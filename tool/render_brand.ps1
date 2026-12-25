# Render the brand's absolute M/L/C/Z paths for pre-adaptive launchers.
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
$root = Split-Path $PSScriptRoot
[xml]$svg = Get-Content "$root/assets/icons/chuvash/brand.svg" -Raw
function Render-Icon($size,$dest) {
  $bmp = New-Object Drawing.Bitmap($size,$size)
  $g = [Drawing.Graphics]::FromImage($bmp)
  try {
    $g.SmoothingMode = 'AntiAlias'
    $g.ScaleTransform($size/108,$size/108)
    $frame = New-Object Drawing.Drawing2D.GraphicsPath
    $fill=New-Object Drawing.SolidBrush([Drawing.ColorTranslator]::FromHtml($svg.svg.rect.fill))
    try {
      $frame.AddArc(0,0,52,52,180,90)
      $frame.AddArc(56,0,52,52,270,90)
      $frame.AddArc(56,56,52,52,0,90)
      $frame.AddArc(0,56,52,52,90,90)
      $frame.CloseFigure()
      $g.FillPath($fill,$frame)
    } finally { $frame.Dispose(); $fill.Dispose() }
    $g.TranslateTransform(-13.5,-12)
    $g.ScaleTransform(1.25,1.25)
    foreach($shape in $svg.svg.g.path){
      $p=New-Object Drawing.Drawing2D.GraphicsPath
      $brush=New-Object Drawing.SolidBrush([Drawing.ColorTranslator]::FromHtml($shape.fill))
      try {
        foreach($part in [regex]::Matches($shape.d,'[MLCZ][0-9 ]*')){
          $v=[int[]]($part.Value.Substring(1).Trim() -split ' ')
          switch($part.Value[0]){
            'M' { $x=$v[0]; $y=$v[1] }
            'L' { $p.AddLine($x,$y,$v[0],$v[1]); $x=$v[0];$y=$v[1] }
            'C' { $p.AddBezier($x,$y,$v[0],$v[1],$v[2],$v[3],$v[4],$v[5]); $x=$v[4];$y=$v[5] }
            'Z' { $p.CloseFigure() }
          }
        }
        $g.FillPath($brush,$p)
      } finally { $p.Dispose(); $brush.Dispose() }
    }
    $bmp.Save($dest,[Drawing.Imaging.ImageFormat]::Png)
  } finally { $g.Dispose(); $bmp.Dispose() }
}
foreach($entry in @{mdpi=48;hdpi=72;xhdpi=96;xxhdpi=144;xxxhdpi=192}.GetEnumerator()){
  Render-Icon $entry.Value "$root/android/app/src/main/res/mipmap-$($entry.Key)/ic_launcher.png"
}
Render-Icon 512 "$root/tool/Chavash-icon.png"
