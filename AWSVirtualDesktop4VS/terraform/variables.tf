variable "region"            { type = string, default = "us-east-2" } # Ohio
variable "project_name"      { type = string, default = "workspaces-vdi" }
variable "cidr_block"        { type = string, default = "10.50.0.0/16" }
variable "public_subnet_az1" { type = string, default = "10.50.0.0/24" }
variable "public_subnet_az2" { type = string, default = "10.50.1.0/24" }
variable "private_subnet_az1"{ type = string, default = "10.50.10.0/24" }
variable "private_subnet_az2"{ type = string, default = "10.50.11.0/24" }

# Directory / WorkSpaces settings
variable "directory_name"    { type = string, default = "corp.local" }
variable "directory_password"{ type = string }
variable "directory_size"    { type = string, default = "Small" } # Simple AD: Small | Large

# Bundle resolution: leave empty to auto-resolve via helper script; or set explicitly.
variable "workspaces_bundle" { type = string, default = "" }

variable "user_list"         { type = list(string), default = ["student1","student2"] }
variable "user_password"     { type = string }

# SSM
variable "enable_ssm"        { type = bool, default = true }
