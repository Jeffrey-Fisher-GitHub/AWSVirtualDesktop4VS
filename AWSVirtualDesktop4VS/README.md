# AWSVirtualDesktop4VS (Ohio / us-east-2)

Turnkey project to deploy **Amazon WorkSpaces (Windows 11)** desktops in **us-east-2 (Ohio)** with:
- Private subnets + NAT (secure outbound internet)
- Simple AD (or swap to AWS Managed Microsoft AD)
- One WorkSpace per user
- **GPU-first bundle resolution** to "max out the video card" (tries **GraphicsPro.g4dn**, then **Graphics.g4dn**, else **PowerPro** as CPU-only fallback)
- Volumes: **Root 175 GiB**, **User 100 GiB** (GPU bundles require root >= 175 GiB)
- Scripts to silently install **Visual Studio 2022 Community** with VB/.NET workloads
- Option A: GPO startup/logon installer
- Option B: AWS Systems Manager (SSM) Run Command installer

> **Requirements**
> - Terraform >= 1.6
> - AWS CLI v2 (configured for us-east-2)
> - PowerShell (for SSM helper, optional)
> - (Optional) Domain-joined WorkSpaces if using GPO option

## Quick start

```bash
git clone https://github.com/Jeffrey-Fisher-GitHub/AWSVirtualDesktop4VS.git
cd AWSVirtualDesktop4VS

# Set secrets
export TF_VAR_directory_password='ChangeThis-StrongPassw0rd!'
export TF_VAR_user_password='TempPassw0rd!23'

# Pick users (and optionally add emails in directory later)
sed -n '1,200p' terraform/tfvars.example

# (Optional) Resolve and pin a specific **Windows 11 GPU** bundle id for us-east-2
./deploy/resolve_bundle_id.sh   # prints best bundle id
# Then edit terraform/tfvars.example and set workspaces_bundle to that value.

# Plan & deploy
./deploy/plan.sh
./deploy/deploy.sh

# Install Visual Studio on WorkSpaces
# Option A: attach GPO with scripts/ad_logon_startup.ps1
# Option B: run deploy/run_vs_install_ssm.ps1 (requires SSM visibility)
```

## Notes
- Availability of bundles varies by account/region. Use `resolve_bundle_id.sh` to find a GPU Windows 11 bundle in **us-east-2**.
- GPU bundles (Graphics*.g4dn) have root volume constraints; we set **175 GiB** root to satisfy those.
- If you need Windows 11 but GPU is unavailable, the resolver falls back to **PowerPro (8 vCPU / 32 GiB)**.
- You can create a **custom image + custom bundle** after installing Visual Studio once, then launch future WorkSpaces from that bundle for faster student setup.
