[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$ErrorActionPreference = "Stop"
$newDir = "C:\Temp\vs"
New-Item -ItemType Directory -Force -Path $newDir | Out-Null
