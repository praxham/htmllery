# Writes all folders and media paths into the MEDIA array in gallery.html.
$ErrorActionPreference = "Stop"
Set-Location -LiteralPath $PSScriptRoot

$htmlPath = Join-Path $PSScriptRoot "gallery.html"
$utf8 = New-Object System.Text.UTF8Encoding($false)
$mediaExtensions = @(
  "jpg", "jpeg", "png", "gif", "webp", "bmp", "avif", "svg",
  "mp4", "webm", "mov", "m4v", "ogv", "mkv"
)

if (-not (Test-Path -LiteralPath $htmlPath)) {
  [Console]::Error.WriteLine("Error: gallery.html was not found next to this script.")
  exit 1
}

$text = [System.IO.File]::ReadAllText($htmlPath, $utf8)

if (-not ($text.Contains("MEDIA:START") -and $text.Contains("MEDIA:END"))) {
  [Console]::Error.WriteLine("Error: gallery.html has no MEDIA markers. Use the new gallery.html.")
  exit 1
}

$paths = New-Object System.Collections.Generic.List[string]

function Add-Entries($folder, $prefix) {
  foreach ($item in Get-ChildItem -LiteralPath $folder -ErrorAction SilentlyContinue) {
    if ($item.Name.StartsWith(".")) { continue }

    if ($item.PSIsContainer) {
      if ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) { continue }
      $paths.Add($prefix + $item.Name + "/")
      Add-Entries $item.FullName ($prefix + $item.Name + "/")
    }
    elseif ($mediaExtensions -contains $item.Extension.TrimStart(".")) {
      $paths.Add($prefix + $item.Name)
    }
  }
}

Add-Entries $PSScriptRoot ""

$sortedPaths = $paths.ToArray()
[Array]::Sort($sortedPaths, [System.StringComparer]::Ordinal)

$listLines = New-Object System.Collections.Generic.List[string]
$listLines.Add("    const MEDIA = [")
foreach ($path in $sortedPaths) {
  $escaped = $path.Replace('\', '\\').Replace('"', '\"').Replace('<', '\' + 'u003c').Replace("`t", '\t')
  $listLines.Add('      "' + $escaped + '",')
}
$listLines.Add("    ];")

$newline = if ($text.Contains("`r`n")) { "`r`n" } else { "`n" }
$output = New-Object System.Collections.Generic.List[string]
$skipping = $false
$done = $false

foreach ($line in ($text -split "\r?\n")) {
  if (-not $done -and -not $skipping -and $line.Contains("/* MEDIA:START */")) {
    $output.Add($line)
    $output.AddRange($listLines)
    $skipping = $true
    continue
  }

  if ($skipping -and $line.Contains("/* MEDIA:END */")) {
    $skipping = $false
    $done = $true
  }

  if (-not $skipping) { $output.Add($line) }
}

if (-not $done) {
  [Console]::Error.WriteLine("Error: could not find both /* MEDIA:START */ and /* MEDIA:END */ markers.")
  exit 1
}

[System.IO.File]::WriteAllText($htmlPath, ($output -join $newline), $utf8)
Write-Host "Wrote $($sortedPaths.Count) paths to gallery.html"