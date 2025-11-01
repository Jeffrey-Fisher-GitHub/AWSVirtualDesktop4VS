# Run as Administrator
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$ErrorActionPreference = "Stop"

$WorkDir = "C:\Temp\vs"
New-Item -ItemType Directory -Force -Path $WorkDir | Out-Null
Set-Location $WorkDir

# Visual Studio 2022 Community bootstrapper (swap to Professional/Enterprise if licensed)
$vsUrl = "https://aka.ms/vs/17/release/vs_Community.exe"
$vsExe = Join-Path $WorkDir "vs_Community.exe"
Invoke-WebRequest -Uri $vsUrl -OutFile $vsExe

# Workloads: VB/.NET desktop + ASP.NET
$workloads = @(
  "--add", "Microsoft.VisualStudio.Workload.ManagedDesktop",
  "--add", "Microsoft.VisualStudio.Workload.NetWeb"
)

# Recommended components
$components = @(
  "--add", "Component.DotNet.7.0.SDK",
  "--add", "Component.DotNet.8.0.SDK"
)

$arguments = @(
  "--quiet", "--wait", "--norestart",
  "--includeRecommended",
  "--installPath", "C:\Program Files\Microsoft Visual Studio\2022\Community"
) + $workloads + $components

Write-Host "Starting Visual Studio install..."
$process = Start-Process -FilePath $vsExe -ArgumentList $arguments -Wait -PassThru
if ($process.ExitCode -eq 0) {
  Write-Host "Visual Studio installation completed successfully."
} else {
  Write-Error "Visual Studio installer exited with code $($process.ExitCode)"
  exit $process.ExitCode
}
