
param()

$ErrorActionPreference = "Stop"

$repoRoot     = Split-Path -Parent $PSScriptRoot
$envFile      = Join-Path $repoRoot "config\env.local.txt"
$mapFile      = Join-Path $PSScriptRoot "nodes.map"
$repoWorkflow = Join-Path $repoRoot "workflow"
$Utf8         = [System.Text.UTF8Encoding]::new($false)

if (-not (Test-Path -LiteralPath $envFile)) { throw "Falta $envFile" }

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

function Set-SourceCodePlaceholder {
    param(
        [string]$SettingsPath,
        [string]$Placeholder
    )

    $raw = [System.IO.File]::ReadAllText($SettingsPath)
    $prefix = '<entry key="sourceCode" type="xstring" value="'
    $start = $raw.IndexOf($prefix)
    if ($start -lt 0) { return }

    $valueStart = $start + $prefix.Length
    $end = $raw.IndexOf('"/>', $valueStart)
    if ($end -lt 0) { $end = $raw.IndexOf('" />', $valueStart) }
    if ($end -lt 0) { return }

    $inline = [System.Net.WebUtility]::HtmlEncode(
        $Placeholder.Replace("`r`n", "%%00010").Replace("`n", "%%00010").Replace("`r", "%%00010")
    )
    $new = $raw.Substring(0, $valueStart) + $inline + $raw.Substring($end)
    [System.IO.File]::WriteAllText($SettingsPath, $new, $Utf8)
}

$cfg = Read-EnvFile $envFile
foreach ($k in @("KNIME_WORKSPACE", "WORKFLOW_NAME")) {
    if (-not $cfg.ContainsKey($k) -or [string]::IsNullOrWhiteSpace($cfg[$k])) {
        throw "Falta la clave '$k' en $envFile"
    }
}

$source = Join-Path $cfg["KNIME_WORKSPACE"] $cfg["WORKFLOW_NAME"]
if (-not (Test-Path -LiteralPath $source)) { throw "No existe el workflow en workspace: $source" }

Write-Host "Copiando workspace -> repo (workflow/) ..."
if (Test-Path -LiteralPath $repoWorkflow) {
    Remove-Item -Recurse -Force -LiteralPath $repoWorkflow
}
New-Item -ItemType Directory -Path $repoWorkflow -Force | Out-Null

robocopy $source $repoWorkflow /E /R:1 /W:1 `
    /XD .artifacts internal internalTables `
    /XF .savedWithData .knimeLock workflow.svg *.knwf ejecutar*.bat controlador_envio.table `
    /NFL /NDL /NJH /NJS /NP | Out-Null
if ($LASTEXITCODE -ge 8) { throw "robocopy fallo con codigo $LASTEXITCODE" }

Write-Host "Reemplazando valores reales por tokens __KEY__ en settings.xml ..."
$skipKeys = @("KNIME_WORKSPACE", "WORKFLOW_NAME", "KNIME_EXE")
$files = Get-ChildItem -LiteralPath $repoWorkflow -Recurse -Filter "settings.xml"
foreach ($f in $files) {
    $c = [System.IO.File]::ReadAllText($f.FullName)
    foreach ($k in $cfg.Keys) {
        if ($k -in $skipKeys) { continue }
        $v = $cfg[$k]
        if ([string]::IsNullOrEmpty($v)) { continue }
        $c = $c.Replace($v, "__${k}__")
        $vXml = $v.Replace("&", "&amp;").Replace('"', "&quot;").Replace("<", "&lt;").Replace(">", "&gt;")
        if ($vXml -ne $v) { $c = $c.Replace($vXml, "__${k}__") }
    }
    $c = [regex]::Replace(
        $c,
        'value="[0-9]{5,}&amp;[^"]*HMAC-SHA256"',
        'value="missing"'
    )
    [System.IO.File]::WriteAllText($f.FullName, $c, $Utf8)
}

if (Test-Path -LiteralPath $mapFile) {
    foreach ($line in Get-Content -LiteralPath $mapFile) {
        $t = $line.Trim()
        if (-not $t -or $t.StartsWith("#")) { continue }
        $parts = ($t -split '\s{2,}|\t+') | Where-Object { $_ -ne "" }
        if ($parts.Count -lt 3 -or $parts[1].Trim() -ne "python") { continue }

        $settingsFile = Join-Path $repoWorkflow $parts[0].Trim()
        $srcFile = $parts[2].Trim()
        if (Test-Path -LiteralPath $settingsFile) {
            Set-SourceCodePlaceholder -SettingsPath $settingsFile -Placeholder ("# placeholder - regenerado por deploy.ps1 desde " + $srcFile)
        }
    }
}

Write-Host ""
Write-Host "Sanitize OK. Revisa con git diff antes de commitear."
