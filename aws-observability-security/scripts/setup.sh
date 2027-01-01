#!/usr/bin/env bash
# Run on the EC2 instance from the repo root: sudo bash scripts/setup.sh
set -euo pipefail
dnf install -y docker amazon-cloudwatch-agent
systemctl enable --now docker
mkdir -p /usr/local/lib/docker/cli-plugins
curl -fsSL https://github.com/docker/compose/releases/download/v2.39.1/docker-compose-linux-x86_64 \
  -o /usr/local/lib/docker/cli-plugins/docker-compose
chmod +x /usr/local/lib/docker/cli-plugins/docker-compose
/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl -a fetch-config -m ec2 \
  -c file:"$PWD"/cloudwatch/agent.json -s
[ -f .env ] || { echo "GRAFANA_PASSWORD=$(openssl rand -hex 12)" > .env; chmod 600 .env; }
docker compose up -d
echo "Grafana user: admin"; cat .env
