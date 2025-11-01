# GPO startup/logon script
$flag = "C:\ProgramData\.vs_installed.flag"
if (Test-Path $flag) { return }

try {
  & "C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe" -ExecutionPolicy Bypass -File "C:\Temp\vs\install_prereqs.ps1"
  & "C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe" -ExecutionPolicy Bypass -File "C:\Temp\vs\install_vs_2022.ps1"
  New-Item -ItemType File -Force -Path $flag | Out-Null
} catch {
  Write-Error $_
  Exit 1
}
