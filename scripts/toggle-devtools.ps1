param(
  [ValidateSet("on", "off", "status")]
  [string]$Action = "status",
  [string]$ConfigDir = (Join-Path $env:APPDATA "Claude")
)

$ErrorActionPreference = "Stop"
$ConfigFile = Join-Path $ConfigDir "developer_settings.json"

if ($Action -eq "status") {
  Write-Host "Config path: $ConfigFile"
  if (Test-Path $ConfigFile) {
    Get-Content -Raw -Encoding UTF8 $ConfigFile
  } else {
    Write-Host "(not created yet; allowDevTools is disabled by default)"
  }
  exit 0
}

New-Item -ItemType Directory -Force $ConfigDir | Out-Null
$data = @{}
if (Test-Path $ConfigFile) {
  Copy-Item -Force $ConfigFile "$ConfigFile.bak"
  $raw = (Get-Content -Raw -Encoding UTF8 $ConfigFile).Trim()
  if ($raw) {
    $parsed = $raw | ConvertFrom-Json
    foreach ($prop in $parsed.PSObject.Properties) {
      $data[$prop.Name] = $prop.Value
    }
  }
}

$data["allowDevTools"] = ($Action -eq "on")
$json = ($data | ConvertTo-Json -Depth 10) + "`n"
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($ConfigFile, $json, $utf8NoBom)

Write-Host "Updated $ConfigFile`: allowDevTools = $($data['allowDevTools'])"
if ($Action -eq "on") {
  Write-Host "Done. Quit Claude Desktop completely from system tray and relaunch, then press Ctrl+Shift+Alt+I."
} else {
  Write-Host "Done. Quit and relaunch Claude Desktop to hide DevTools (your login session is preserved)."
}
