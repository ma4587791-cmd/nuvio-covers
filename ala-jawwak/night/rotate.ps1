# Writes today's 5 series + 5 films. The pick depends only on the date, so a rerun gives the same list.
param([datetime]$Date = [datetime]::UtcNow, [string]$Out = (Split-Path $PSScriptRoot -Parent))
$ErrorActionPreference = 'Stop'
$utf8 = New-Object Text.UTF8Encoding $false
$perDay = 5
$day = [int][math]::Floor(($Date.Date - [datetime]'2026-12-24').TotalDays)
foreach ($type in 'series', 'movie') {
  $pool = @([IO.File]::ReadAllLines([IO.Path]::Combine($PSScriptRoot, "$type.txt"), $utf8) | Where-Object { $_ })
  if ($pool.Count -lt $perDay) { throw "$type pool has only $($pool.Count) titles" }
  $start = ((($day * $perDay) % $pool.Count) + $pool.Count) % $pool.Count
  $pick = 0..($perDay - 1) | ForEach-Object { $pool[($start + $_) % $pool.Count] }
  $json = '{"metas":[' + ($pick -join ',') + '],"cacheMaxAge":3600}'
  $null = $json | ConvertFrom-Json
  $dir = [IO.Path]::Combine($Out, 'catalog', $type, 'jaw-night')
  $null = New-Item -ItemType Directory -Force $dir
  [IO.File]::WriteAllText([IO.Path]::Combine($Out, 'catalog', $type, 'jaw-night.json'), $json, $utf8)
  [IO.File]::WriteAllText([IO.Path]::Combine($dir, 'genre=All.json'), $json, $utf8)
  "$type day $day start $start"
}
