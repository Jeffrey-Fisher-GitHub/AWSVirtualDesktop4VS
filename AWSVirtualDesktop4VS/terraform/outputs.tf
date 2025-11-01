output "vpc_id"       { value = aws_vpc.this.id }
output "directory_id" { value = aws_directory_service_directory.simple_ad.id }
output "workspaces_user_map" {
  value = { for u, ws in aws_workspaces_workspace.desktops : u => ws.id }
}
