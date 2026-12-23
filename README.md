# GreenGrid Solar Farm Operations Portal

Node.js app on AWS EC2 (Docker), provisioned by Terraform, configured by Ansible, released by GitHub Actions.

## Folders
- `app/` source code, tests, Dockerfile
- `terraform/` infrastructure and monitoring
- `ansible/` server configuration
- `.github/workflows/` CI/CD pipeline
- `docs/` design notes, reports, evidence screenshots

## Run locally
    cd app && npm ci && npm test && npm start

## Release and rollback
Merge to `main` to release (needs approval). Actions > Run workflow > `rollback` + version to roll back.
