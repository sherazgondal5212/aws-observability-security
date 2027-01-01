# AWS Observability and Runtime Security Stack

Metrics, logs and threat detection for a containerised application on Amazon Linux 2023.

**Status: deployed and tested on AWS (us-east-1, January 2027), then torn down.**

![Grafana dashboard](1798800886527_image.png)

## Tools
AWS EC2, Docker Compose, Prometheus, Grafana, Loki, Grafana Alloy, Falco, CloudWatch

## Architecture
    app, node-exporter --> Prometheus ----------------> Grafana
    container logs (incl. Falco) --> Alloy --> Loki --> Grafana
    EC2 + CloudWatch agent --> CloudWatch

## Deploy
1. In AWS CloudShell, clone the repository and `cd aws-observability-security/aws-observability-security`.
2. Run `MY_IP=<your public IP> bash scripts/create-ec2.sh`.
3. Connect with SSM, install git, clone the repository and `cd` into the same folder.
4. Run `sudo bash scripts/setup.sh`.
5. Open `http://<EC2 public IP>:3000`.

## Test
`sudo bash scripts/test.sh`

## Verified results
- Request (200/500), CPU and Falco event panels showed data in Grafana
- Falco detected a read of /etc/shadow and a pip run inside a container
- Prometheus HighErrorRate alert fired at a 20% error rate
- CloudWatch received memory and disk metrics
- EC2 instance terminated and its volume removed after testing

## Issue solved
Falco 0.41.3 crash-looped because the kernel verifier rejected its eBPF probe
(signal_deliver). Upgrading to Falco 0.45.2 fixed it.

## Cleanup
In CloudShell: `bash scripts/cleanup.sh`

## Lab limitations
Grafana uses plain HTTP restricted to one IP. Falco runs privileged and Alloy reads the
Docker socket. Containers can reach the instance role. Alerts have no notification channel.
Production would need TLS, notifications, tighter IAM and high availability.
