
param()

$ErrorActionPreference = "Stop"

$repoRoot     = Split-Path -Parent $PSScriptRoot
$envFile      = Join-Path $repoRoot "config\env.local.txt"
$exampleFile  = Join-Path $repoRoot "config\env.local.example.txt"
$mapFile      = Join-Path $PSScriptRoot "nodes.map"
$repoWorkflow = Join-Path $repoRoot "workflow"
$Utf8         = [System.Text.UTF8Encoding]::new($false)

if (-not (Test-Path -LiteralPath $envFile)) {
    Write-Host ""
    Write-Host "No se encontro $envFile"
    Write-Host "Copia '$exampleFile' como 'env.local.txt' y completa los valores reales."
    throw "Falta config\env.local.txt"
}

function Read-EnvFile([string]$path) {
    $values = @{}
    foreach ($line in Get-Content -LiteralPath $path) {
        $t = $line.Trim()
        if (-not $t -or $t.StartsWith("#")) { continue }
        $p = $t -split "=", 2
        if ($p.Count -eq 2) { $values[$p[0].Trim()] = $p[1] }
    }
    return $values
}

function Convert-ToKnimeInline([string]$v) {
    if ($null -eq $v) { return "" }
    return $v.Replace("`r`n", "%%00010").Replace("`n", "%%00010").Replace("`r", "%%00010")
}

function Set-SourceCodeValue {
    param(
        [string]$SettingsPath,
        [string]$Code
    )

    $raw = [System.IO.File]::ReadAllText($SettingsPath)
    $prefix = '<entry key="sourceCode" type="xstring" value="'
    $start = $raw.IndexOf($prefix)
    if ($start -lt 0) { throw "No se encontro sourceCode en $SettingsPath" }

    $valueStart = $start + $prefix.Length
    $end = $raw.IndexOf('"/>', $valueStart)
    if ($end -lt 0) { $end = $raw.IndexOf('" />', $valueStart) }
    if ($end -lt 0) { throw "No se pudo ubicar cierre sourceCode en $SettingsPath" }

    $inline = [System.Net.WebUtility]::HtmlEncode((Convert-ToKnimeInline $Code))
    $new = $raw.Substring(0, $valueStart) + $inline + $raw.Substring($end)
    [System.IO.File]::WriteAllText($SettingsPath, $new, $Utf8)
}

$cfg = Read-EnvFile $envFile
$required = @("KNIME_WORKSPACE", "WORKFLOW_NAME")
foreach ($k in $required) {
    if (-not $cfg.ContainsKey($k) -or [string]::IsNullOrWhiteSpace($cfg[$k])) {
        throw "Falta la clave '$k' en $envFile"
    }
}

if (-not (Test-Path -LiteralPath $repoWorkflow)) {
    throw "No existe la carpeta workflow del repo: $repoWorkflow"
}

if (-not (Test-Path -LiteralPath $cfg["KNIME_WORKSPACE"])) {
    throw "KNIME_WORKSPACE no existe: $($cfg['KNIME_WORKSPACE'])"
}

$target = Join-Path $cfg["KNIME_WORKSPACE"] $cfg["WORKFLOW_NAME"]
Write-Host "Destino workspace: $target"

if (-not (Test-Path -LiteralPath $target)) {
    New-Item -ItemType Directory -Path $target -Force | Out-Null
}

Get-ChildItem -LiteralPath $target -Recurse -Force -ErrorAction SilentlyContinue |
    Where-Object {
        ($_.PSIsContainer -and ($_.Name -eq "internal" -or $_.Name -eq "internalTables" -or $_.Name -like "port_*" -or $_.Name -eq ".artifacts")) -or
        (-not $_.PSIsContainer -and ($_.Name -eq ".savedWithData" -or $_.Name -eq ".knimeLock"))
    } | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue

Write-Host "Copiando workflow repo -> workspace ..."
robocopy $repoWorkflow $target /E /R:1 /W:1 /NFL /NDL /NJH /NJS /NP | Out-Null
if ($LASTEXITCODE -ge 8) { throw "robocopy fallo con codigo $LASTEXITCODE" }

Write-Host "Inyectando valores segun nodes.map ..."
foreach ($line in Get-Content -LiteralPath $mapFile) {
    $t = $line.Trim()
    if (-not $t -or $t.StartsWith("#")) { continue }
    $parts = ($t -split '\s{2,}|\t+') | Where-Object { $_ -ne "" }
    if ($parts.Count -lt 2) { continue }

    $relPath = $parts[0].Trim()
    $mode    = $parts[1].Trim()
    $srcFile = if ($parts.Count -ge 3) { $parts[2].Trim() } else { $null }

    $settingsFile = Join-Path $target $relPath
    if (-not (Test-Path -LiteralPath $settingsFile)) {
        throw "nodes.map apunta a un archivo inexistente: $settingsFile"
    }

    if ($mode -eq "replace") {
        $xml = [System.IO.File]::ReadAllText($settingsFile)
        foreach ($k in $cfg.Keys) {
            $xml = $xml.Replace("__${k}__", $cfg[$k])
        }
        [System.IO.File]::WriteAllText($settingsFile, $xml, $Utf8)
        Write-Host "  replace : $relPath"
    }
    elseif ($mode -eq "python") {
        if (-not $srcFile) { throw "modo python requiere source file ($relPath)" }
        $srcPath = Join-Path $repoRoot $srcFile
        if (-not (Test-Path -LiteralPath $srcPath)) { throw "No existe $srcPath" }

        $py = [System.IO.File]::ReadAllText($srcPath)
        foreach ($k in $cfg.Keys) {
            $py = $py.Replace("__${k}__", $cfg[$k])
        }

        Set-SourceCodeValue -SettingsPath $settingsFile -Code $py
        Write-Host "  python  : $relPath <- $srcFile"
    }
    else {
        throw "Modo desconocido en nodes.map: '$mode'"
    }
}

Write-Host ""
Write-Host "Deploy OK."
