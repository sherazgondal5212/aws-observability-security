# AWS Observability and Runtime Security Stack

Metrics, logs and threat detection for a containerised application on Amazon Linux 2023.

**Status: written, not yet deployed or verified.**

## Architecture
    app, node-exporter --> Prometheus ----------------> Grafana
    container logs (incl. Falco) --> Alloy --> Loki --> Grafana
    EC2 + CloudWatch agent --> CloudWatch ------------> Grafana

Loki is used instead of ELK to fit a small instance. Alloy ships the logs (Promtail is end of life).

## Deploy
1. Push this folder to a GitHub repository.
2. In CloudShell, clone it and run `MY_IP=x.x.x.x bash scripts/create-ec2.sh`.
3. Connect with SSM, then: `sudo dnf install -y git`, clone the repo, `cd` into it.
4. `sudo bash scripts/setup.sh`
5. Open `http://<EC2-public-IP>:3000`, dashboard "Observability and Runtime Security".

## Test
`sudo bash scripts/test.sh`

## Evidence checklist
- [ ] All containers up (`sudo docker compose ps`)
- [ ] Dashboard shows requests, CPU and logs
- [ ] Falco events visible (sensitive file read, package manager)
- [ ] HighErrorRate firing (`curl -s localhost:9090/api/v1/alerts`)
- [ ] CloudWatch shows CWAgent memory and disk metrics
- [ ] Cleanup completed

## Cleanup (stops billing)
`bash scripts/cleanup.sh`

## Lab limitations
Grafana is plain HTTP restricted to one IP. Falco runs privileged and Alloy reads the Docker socket.
Containers can reach the instance role. Alerts have no notification channel yet.
Production would need TLS, notifications, tighter IAM and high availability.
