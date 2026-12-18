$ErrorActionPreference = 'Stop'
$ffmpeg = 'C:\Program Files\Krita (x64)\bin\ffmpeg.exe'
$ffprobe = 'C:\Program Files\Krita (x64)\bin\ffprobe.exe'
$manifestPath = 'F:\Mobile Game V2\gpt_out\AUDIO01-manifest.json'
$items = @(Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json)
foreach ($item in $items) {
    $target = [string]$item.target
    $wanted = [double]$item.requested_seconds
    if ($wanted -lt 0.5) {
        $temporary = [System.IO.Path]::ChangeExtension($target, '.trim.mp3')
        & $ffmpeg -hide_banner -loglevel error -y -i $target -af "atrim=duration=$($wanted.ToString([cultureinfo]::InvariantCulture)),asetpts=PTS-STARTPTS" -codec:a libmp3lame -b:a 128k $temporary
        if ($LASTEXITCODE -ne 0) { throw "Trim failed for $target" }
        Move-Item -LiteralPath $temporary -Destination $target -Force
        $item | Add-Member -NotePropertyName trimmed -NotePropertyValue $true
    }
    $duration = & $ffprobe -v error -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 $target
    if ($LASTEXITCODE -ne 0) { throw "Probe failed for $target" }
    $item | Add-Member -NotePropertyName actual_seconds -NotePropertyValue ([double]::Parse($duration, [cultureinfo]::InvariantCulture))
    & $ffmpeg -hide_banner -loglevel error -i $target -f null NUL 2>&1 | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "Decode failed for $target" }
    $item.bytes = (Get-Item -LiteralPath $target).Length
}
$items | ConvertTo-Json -Depth 3 | Set-Content -LiteralPath $manifestPath -Encoding utf8
$items | Select-Object name,requested_seconds,actual_seconds,trimmed | Format-Table -AutoSize
