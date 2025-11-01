param(
  [string]$SSMDocName = "Install-VisualStudio-2022",
  [string]$TagKey = "Name",
  [string]$TagValueFilter = "workspaces-vdi-*"
)

$docPath = Join-Path $PSScriptRoot "..\scripts\ssm_document_install_vs.yaml"
$docContent = Get-Content -Raw -Path $docPath

aws ssm create-document `
  --name $SSMDocName `
  --content "$docContent" `
  --document-type "Command" `
  --query "DocumentDescription.Name" `
  --output text 2>$null `
  | Out-Null

if ($LastExitCode -ne 0) {
  aws ssm update-document --name $SSMDocName --content "$docContent" | Out-Null
}

$targets = @(@{ Key = "tag:$TagKey"; Values = @($TagValueFilter) })
$cmdId = aws ssm send-command `
  --document-name $SSMDocName `
  --targets "$(ConvertTo-Json $targets)" `
  --max-concurrency "5" `
  --max-errors "1" `
  --timeout-seconds 7200 `
  --comment "Install Visual Studio 2022" `
  --query "Command.CommandId" `
  --output text

Write-Host "SSM CommandId: $cmdId"
