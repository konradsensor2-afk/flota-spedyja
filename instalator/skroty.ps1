$w = New-Object -ComObject WScript.Shell
$cel = $env:CEL
foreach ($d in @([Environment]::GetFolderPath('Desktop'), [Environment]::GetFolderPath('Programs'))) {
  $s = $w.CreateShortcut((Join-Path $d 'Spedycja Flota 2.0.lnk'))
  $s.TargetPath = Join-Path $env:WINDIR 'System32\wscript.exe'
  $s.Arguments = '"' + (Join-Path $cel 'Start.vbs') + '"'
  $s.IconLocation = (Join-Path $cel 'ikona.ico')
  $s.WorkingDirectory = $cel
  $s.Description = 'Spedycja Flota 2.0 - pelna wersja (z automatyczna aktualizacja)'
  $s.Save()
}
