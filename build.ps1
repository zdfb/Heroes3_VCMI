param([Parameter(Mandatory=$true)][string]$GameDir)
$ErrorActionPreference='Stop'
$game=(Resolve-Path -LiteralPath $GameDir).Path
Set-Location $PSScriptRoot
Add-Type -AssemblyName System.IO.Compression.FileSystem
$inputs=@{
 'VCMI-Windows.zip'='0A530799085C1A135F9686D49D859BEAB8741869DCD9FE0877EF428CA0830D88'
 'VCMI-Sources.tar.gz'='E5822C193348534BB25D14E04EBEC2D241058D12FA84BEAA8234EE016710EB7A'
 'NotoSansSC.ttf'='A3041811A78C361B1DE50F953C805E0244951C21C5BD412F7232EF0D899AF0DA'
 'OFL.txt'='1C05C68C34F9708415AADA51F17E1B0092D2CEA709BF4A94CD38114F9E73D7D9'
}
foreach($name in $inputs.Keys){
 if((Get-FileHash "dist\$name").Hash -ne $inputs[$name]){throw "Checksum mismatch: $name"}
}
$dir=Join-Path "$PSScriptRoot\dist" ([guid]::NewGuid().ToString('N'))
[IO.Compression.ZipFile]::ExtractToDirectory("$PSScriptRoot\dist\VCMI-Windows.zip",$dir)
foreach($d in 'Data','Maps','MP3'){New-Item -ItemType Directory "$dir\$d" -Force | Out-Null}
foreach($file in 'H3ab_ahd.snd','H3ab_ahd.vid','H3ab_bmp.lod','H3ab_spr.lod','H3bitmap.lod','H3sprite.lod','Heroes3.snd','VIDEO.VID'){
 Copy-Item -LiteralPath "$game\Data\$file" "$dir\Data"
}
foreach($kind in 'Maps\*.h3m','Maps\*.tut','MP3\*.mp3'){
 $target=Split-Path $kind
 Get-ChildItem "$game\$kind" -File | Copy-Item -Destination "$dir\$target"
}
if (!(Test-Path "$dir\MP3\MAINMENU.MP3") -or !(Test-Path "$dir\Maps\*.h3m")) { throw 'Missing maps or music' }
Copy-Item dist\NotoSansSC.ttf "$dir\Data"
Copy-Item dist\OFL.txt,VCMI-LICENSE.txt,VCMI-AUTHORS.h,LICENSE,NOTICE.md $dir
$utf8=[Text.UTF8Encoding]::new($false)
$f="$dir\config\fonts.json"
[IO.File]::WriteAllText($f,([IO.File]::ReadAllText($f) -replace 'Noto\w+-\w+\.ttf','NotoSansSC.ttf'),$utf8)
$zip="$dir.zip"
[IO.Compression.ZipFile]::CreateFromDirectory($dir,$zip,[IO.Compression.CompressionLevel]::Fastest,$false)
$id=(Get-FileHash $zip).Hash.Substring(0,12)
[IO.File]::WriteAllText("$dir.cs",([IO.File]::ReadAllText("$PSScriptRoot\Launcher.cs").Replace('BUILD_ID',$id)),$utf8)
$out="$PSScriptRoot\dist\Heroes3-VCMI-CN.exe"
& "$env:windir\Microsoft.NET\Framework64\v4.0.30319\csc.exe" /nologo /target:winexe /platform:x64 /optimize+ /r:System.IO.Compression.dll /r:System.IO.Compression.FileSystem.dll /r:System.Web.Extensions.dll /r:System.Windows.Forms.dll /r:System.Drawing.dll "/resource:$zip,game.zip" "/out:$out" "$dir.cs"
if($LASTEXITCODE){throw 'Compilation failed'}
"Runtime: $env:LOCALAPPDATA\Heroes3_VCMI\$id"
Get-FileHash $out,dist\VCMI-Sources.tar.gz | ForEach-Object { "$($_.Hash)  $(Split-Path $_.Path -Leaf)" } | Set-Content dist\SHA256SUMS.txt -Encoding ascii
Get-Content dist\SHA256SUMS.txt
