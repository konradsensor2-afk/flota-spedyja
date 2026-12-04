# Spedycja Flota - pobieranie i aktualizacja programu z serwera (Supabase, wymagany klucz licencji)
param([switch]$Instalacja)
$ErrorActionPreference = 'Stop'
$cel = Split-Path -Parent $MyInvocation.MyCommand.Path
$api = 'https://asuczudczefjjrubjxzh.supabase.co/rest/v1/rpc/'
$apikey = 'sb_publishable_qb0NHn3POt1PHyFkCdxOkA_J8zOPK85'
$wynik = 0

function Rpc($nazwa, $dane) {
  $body = [Text.Encoding]::UTF8.GetBytes(($dane | ConvertTo-Json -Compress))
  $r = Invoke-WebRequest -Uri ($api + $nazwa) -Method Post -Body $body -ContentType 'application/json; charset=utf-8' -Headers @{ apikey = $apikey } -TimeoutSec 120 -UseBasicParsing
  $txt = [Text.Encoding]::UTF8.GetString($r.RawContentStream.ToArray())
  Add-Type -AssemblyName System.Web.Extensions
  $js = New-Object System.Web.Script.Serialization.JavaScriptSerializer
  $js.MaxJsonLength = [int]::MaxValue
  return $js.DeserializeObject($txt)
}

try {
  [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
  $klucz = ''
  if (Test-Path "$cel\licencja.txt") { $klucz = (Get-Content "$cel\licencja.txt" -Raw).Trim().ToUpper() }
  if ($klucz -notmatch '^SF(-[A-Z0-9]{4}){4}$') { $wynik = 2; throw 'Brak lub zly klucz licencji' }
  $lok = '0.0.0'
  if ((Test-Path "$cel\wersja.txt") -and (Test-Path "$cel\index.html")) { $lok = (Get-Content "$cel\wersja.txt" -Raw).Trim() }
  $info = Rpc 'sf_aktualizacja' @{ p_klucz = $klucz; p_wersja = $lok }
  if (-not $info['ok']) { $wynik = 2; throw $info['blad'] }
  $nowa = [string]$info['wersja']
  if ($nowa -and ([version]$nowa -gt [version]$lok)) {
    $html = Rpc 'sf_pobierz' @{ p_klucz = $klucz; p_wersja = $nowa }
    $bajty = [Text.Encoding]::UTF8.GetBytes([string]$html)
    $sha = [BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash($bajty)).Replace('-', '')
    if ($sha -ne ([string]$info['sha256']).ToUpper()) { $wynik = 3; throw 'Zla suma kontrolna pobranego programu' }
    $html = ([string]$html).Replace('const SF_LICENCJA="";', 'const SF_LICENCJA="' + $klucz + '";')
    if (Test-Path "$cel\index.html") { Copy-Item "$cel\index.html" "$cel\index_poprzednia.html" -Force }
    [IO.File]::WriteAllText("$cel\index.html", $html, (New-Object Text.UTF8Encoding $false))
    Set-Content -Path "$cel\wersja.txt" -Value $nowa
  }
} catch {
  if ($wynik -eq 0) { $wynik = 1 }
  Set-Content -Path "$cel\ostatni_blad.txt" -Value ((Get-Date -Format 's') + ' ' + $_.Exception.Message)
}

if ($Instalacja) { exit $wynik }
if (-not (Test-Path "$cel\index.html")) {
  Add-Type -AssemblyName PresentationFramework
  [System.Windows.MessageBox]::Show("Nie udalo sie pobrac programu. Sprawdz internet i klucz licencji.`nSerwis: Szewc Konrad, tel. 731 263 588", 'Spedycja Flota') | Out-Null
  exit 1
}
$ch = @("$env:ProgramFiles\Google\Chrome\Application\chrome.exe", "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe", "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
$u = 'file:///' + ((Join-Path $cel 'index.html') -replace '\\','/' -replace ' ','%20')
if ($ch) { Start-Process -FilePath $ch -ArgumentList "--app=`"$u`"" } else { Start-Process (Join-Path $cel 'index.html') }
