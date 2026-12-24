# Installe Godot 4.8 dans tools\godot puis compile build\AfterEveryone.exe
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$root = Split-Path $PSScriptRoot -Parent
$dir = Join-Path $PSScriptRoot 'godot'
$base = 'https://github.com/godotengine/godot-builds/releases/download/4.8-stable'
$godot = Join-Path $dir 'Godot_v4.8-stable_win64_console.exe'
$templates = Join-Path $dir 'editor_data\export_templates\4.8.stable'

function Bar($pct, $text) { Write-Progress -Activity 'After Everyone' -Status "$pct % - $text" -PercentComplete $pct }

function Get-File($name, $from, $to) {
    $out = Join-Path $dir $name
    if (Test-Path $out) { return $out }
    $resp = [Net.HttpWebRequest]::Create("$base/$name").GetResponse()
    $in = $resp.GetResponseStream()
    $file = [IO.File]::Create("$out.part")
    $buf = New-Object byte[] 1MB
    $done = 0; $last = -1
    try {
        while (($n = $in.Read($buf, 0, $buf.Length)) -gt 0) {
            $file.Write($buf, 0, $n); $done += $n
            $p = [int]($from + ($to - $from) * $done / $resp.ContentLength)
            $mb = [int]($done / 1MB)
            if ($mb -ne $last) { Bar $p "Telechargement de $name ($mb / $([int]($resp.ContentLength / 1MB)) Mo)"; $last = $mb }
        }
    } finally { $file.Close(); $in.Close(); $resp.Close() }
    if ($done -ne $resp.ContentLength) { throw "Telechargement incomplet : $name. Relancez compile.bat." }
    Move-Item "$out.part" $out
    return $out
}

function Run-Godot($arguments, $from, $to, $text, $log) {
    $p = Start-Process $godot -ArgumentList $arguments -WorkingDirectory $root -NoNewWindow -PassThru `
        -RedirectStandardOutput "$dir\$log.log" -RedirectStandardError "$dir\$log.err.log"
    $null = $p.Handle
    $clock = [Diagnostics.Stopwatch]::StartNew()
    $pct = $from
    while (-not $p.HasExited) {
        if ($pct -lt $to - 1 -and $clock.Elapsed.TotalSeconds % 5 -lt 1) { $pct++ }
        Bar $pct "$text ($([int]$clock.Elapsed.TotalSeconds) s)"
        Start-Sleep -Seconds 1
    }
    if ($p.ExitCode -ne 0) {
        Get-Content "$dir\$log.err.log" -Tail 20
        throw "$text : echec (journal : tools\godot\$log.err.log)"
    }
}

try {
    New-Item -ItemType Directory -Force $dir, $templates, (Join-Path $root 'build') | Out-Null
    $free = (Get-Item $root).PSDrive.Free
    if ($free -and $free -lt 8GB) { throw 'Il faut au moins 8 Go libres sur ce disque.' }
    if (-not (Test-Path (Join-Path $root 'assets\models\robot_manutention.glb'))) { throw 'Modeles absents de assets\models.' }
    New-Item -ItemType File -Force (Join-Path $dir '_sc_') | Out-Null
    Add-Type -AssemblyName System.IO.Compression.FileSystem

    if (-not (Test-Path $godot)) {
        $zip = Get-File 'Godot_v4.8-stable_win64.exe.zip' 0 10
        [IO.Compression.ZipFile]::ExtractToDirectory($zip, $dir)
        Remove-Item $zip
    }
    if (-not (Test-Path "$templates\windows_release_x86_64.exe")) {
        $tpz = Get-File 'Godot_v4.8-stable_export_templates.tpz' 10 55
        Bar 55 'Extraction des modeles d''export'
        $archive = [IO.Compression.ZipFile]::OpenRead($tpz)
        try {
            foreach ($e in $archive.Entries | Where-Object { $_.Name -like 'windows_*x86_64*' }) {
                [IO.Compression.ZipFileExtensions]::ExtractToFile($e, (Join-Path $templates $e.Name), $true)
            }
        } finally { $archive.Dispose() }
        Remove-Item $tpz
    }
    Run-Godot @('--headless', '--path', '.', '--import') 60 85 'Import des modeles' 'import'
    $exe = Join-Path $root 'build\AfterEveryone.exe'
    if (Test-Path $exe) { Remove-Item $exe }
    Run-Godot @('--headless', '--path', '.', '--export-release', 'Windows', 'build/AfterEveryone.exe') 85 100 'Compilation' 'export'
    if (-not (Test-Path $exe)) { throw 'Aucun exe produit (voir tools\godot\export.err.log).' }
    Write-Progress -Activity 'After Everyone' -Completed
    Write-Host "Termine : $exe" -ForegroundColor Green
} catch {
    Write-Progress -Activity 'After Everyone' -Completed
    Write-Host "Erreur : $($_.Exception.Message)" -ForegroundColor Red
}
