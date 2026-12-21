# AWS Setup

Region: **eu-north-1 (Europe – Stockholm)**

## Instances

| Instance  | AMI               | Type     | Role                     | Security group | Open ports (My IP only) |
|-----------|-------------------|----------|--------------------------|----------------|-------------------------|
| etl-mongo | Amazon Linux 2023 | t3.micro | Source 1: expense data   | etl-mongo-sg   | 22 (SSH), 27017 (MongoDB) |
| etl-mysql | Amazon Linux 2023 | t3.micro | Source 2: emp, dept data | etl-mysql-sg   | 22 (SSH), 3306 (MySQL)    |

## Access

- SSH key: `swe307-key.pem`, stored in `~/.ssh` (WSL), permissions `400`. Never committed.
- SSH aliases are defined in `~/.ssh/config` → `ssh etl-mongo`, `ssh etl-mysql`.
- Real IP addresses are kept in `.env` (git-ignored).

## Notes

- Security group rules allow only my current public IP (`/32`).
  When I change networks (campus Wi-Fi ↔ phone hotspot), I re-select **My IP**
  in both security groups. Check current IP: `curl -s https://checkip.amazonaws.com`
- Instances keep running until the demo, so their public IPs do not change
  (a stop/start assigns new public IPs).
- In production, database ports would not be exposed to the internet;
  access would go through an SSH tunnel / bastion host or a VPN.