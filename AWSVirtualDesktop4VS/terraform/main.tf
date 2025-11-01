locals {
  name = var.project_name
}

# --- VPC ---
resource "aws_vpc" "this" {
  cidr_block           = var.cidr_block
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags = { Name = "${local.name}-vpc" }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.this.id
  tags   = { Name = "${local.name}-igw" }
}

resource "aws_subnet" "public_az1" {
  vpc_id                  = aws_vpc.this.id
  cidr_block              = var.public_subnet_az1
  availability_zone       = "${var.region}a"
  map_public_ip_on_launch = true
  tags = { Name = "${local.name}-public-a" }
}

resource "aws_subnet" "public_az2" {
  vpc_id                  = aws_vpc.this.id
  cidr_block              = var.public_subnet_az2
  availability_zone       = "${var.region}b"
  map_public_ip_on_launch = true
  tags = { Name = "${local.name}-public-b" }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id
  route { cidr_block = "0.0.0.0/0"; gateway_id = aws_internet_gateway.igw.id }
  tags = { Name = "${local.name}-public-rt" }
}
resource "aws_route_table_association" "public_a" {
  subnet_id      = aws_subnet.public_az1.id
  route_table_id = aws_route_table.public.id
}
resource "aws_route_table_association" "public_b" {
  subnet_id      = aws_subnet.public_az2.id
  route_table_id = aws_route_table.public.id
}

# NAT for private subnets -> Internet access
resource "aws_eip" "nat" { domain = "vpc"; tags = { Name = "${local.name}-nat-eip" } }
resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public_az1.id
  tags = { Name = "${local.name}-nat" }
  depends_on = [aws_internet_gateway.igw]
}

resource "aws_subnet" "private_az1" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = var.private_subnet_az1
  availability_zone = "${var.region}a"
  tags = { Name = "${local.name}-private-a" }
}

resource "aws_subnet" "private_az2" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = var.private_subnet_az2
  availability_zone = "${var.region}b"
  tags = { Name = "${local.name}-private-b" }
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.this.id
  route { cidr_block = "0.0.0.0/0"; nat_gateway_id = aws_nat_gateway.nat.id }
  tags = { Name = "${local.name}-private-rt" }
}
resource "aws_route_table_association" "private_a" {
  subnet_id      = aws_subnet.private_az1.id
  route_table_id = aws_route_table.private.id
}
resource "aws_route_table_association" "private_b" {
  subnet_id      = aws_subnet.private_az2.id
  route_table_id = aws_route_table.private.id
}

# SG for WorkSpaces ENIs (egress only)
resource "aws_security_group" "workspaces_sg" {
  name   = "${local.name}-workspaces-sg"
  vpc_id = aws_vpc.this.id
  egress { from_port=0; to_port=0; protocol="-1"; cidr_blocks=["0.0.0.0/0"] }
  tags = { Name = "${local.name}-workspaces-sg" }
}

# Directory
resource "aws_directory_service_directory" "simple_ad" {
  name     = var.directory_name
  password = var.directory_password
  size     = var.directory_size
  type     = "SimpleAD"
  vpc_settings {
    vpc_id     = aws_vpc.this.id
    subnet_ids = [aws_subnet.private_az1.id, aws_subnet.private_az2.id]
  }
  tags = { Name = "${local.name}-simplead" }
}

# Register directory with WorkSpaces
resource "aws_workspaces_directory" "ws_dir" {
  directory_id = aws_directory_service_directory.simple_ad.id
  subnet_ids   = [aws_subnet.private_az1.id, aws_subnet.private_az2.id]

  workspace_access_properties {
    device_type_windows = "ALLOW"
    device_type_web     = "ALLOW"
  }
  self_service_permissions {
    change_compute_type  = true
    increase_volume_size = true
    rebuild_workspace    = true
    restart_workspace    = true
    switch_running_mode  = true
  }
}

# AD users to receive WorkSpaces
resource "aws_directory_service_user" "ws_users" {
  for_each    = toset(var.user_list)
  directory_id = aws_directory_service_directory.simple_ad.id
  name         = each.value
  password     = var.user_password
}

# WorkSpaces - one per user. Bundle id must be provided (resolve via script or set in tfvars).
resource "aws_workspaces_workspace" "desktops" {
  for_each     = toset(var.user_list)
  bundle_id    = var.workspaces_bundle != "" ? var.workspaces_bundle : "DYNAMICALLY_SET_ME"
  directory_id = aws_workspaces_directory.ws_dir.id
  user_name    = each.value

  # GPU bundles (Graphics*.g4dn) require root volume of 80 or 175-2000. We choose 175 to satisfy GPU.
  root_volume_encryption_enabled = true
  user_volume_encryption_enabled = true

  workspace_properties {
    root_volume_size_gib = 175
    user_volume_size_gib = 100
    running_mode                              = "AUTO_STOP"
    running_mode_auto_stop_timeout_in_minutes = 60
  }

  tags = { Owner = each.value, Name = "${local.name}-${each.value}" }
}
