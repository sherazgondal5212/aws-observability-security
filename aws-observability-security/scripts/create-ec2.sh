#!/usr/bin/env bash
# Run in AWS CloudShell: MY_IP=<your laptop public IP> bash scripts/create-ec2.sh
set -euo pipefail
: "${MY_IP:?Set MY_IP to your own public IP}"
NAME=obs-sec-lab
export AWS_DEFAULT_REGION=${AWS_REGION:-us-east-1}

aws iam create-role --role-name $NAME --assume-role-policy-document \
 '{"Version":"2012-10-17","Statement":[{"Effect":"Allow","Principal":{"Service":"ec2.amazonaws.com"},"Action":"sts:AssumeRole"}]}' >/dev/null
for P in AmazonSSMManagedInstanceCore CloudWatchAgentServerPolicy CloudWatchReadOnlyAccess; do
  aws iam attach-role-policy --role-name $NAME --policy-arn arn:aws:iam::aws:policy/$P
done
aws iam create-instance-profile --instance-profile-name $NAME >/dev/null
aws iam add-role-to-instance-profile --instance-profile-name $NAME --role-name $NAME
sleep 15

SG=$(aws ec2 create-security-group --group-name $NAME --description "Grafana from my IP" --query GroupId --output text)
aws ec2 authorize-security-group-ingress --group-id "$SG" --protocol tcp --port 3000 --cidr "$MY_IP/32" >/dev/null

ID=$(aws ec2 run-instances \
  --image-id resolve:ssm:/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64 \
  --instance-type c7i-flex.large --security-group-ids "$SG" \
  --iam-instance-profile Name=$NAME \
  --metadata-options HttpTokens=required,HttpPutResponseHopLimit=2 \
  --block-device-mappings 'DeviceName=/dev/xvda,Ebs={VolumeSize=20,VolumeType=gp3,Encrypted=true}' \
  --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=$NAME}]" \
  --query 'Instances[0].InstanceId' --output text)
aws ec2 wait instance-running --instance-ids "$ID"

aws cloudwatch put-metric-alarm --alarm-name $NAME-high-cpu --namespace AWS/EC2 \
  --metric-name CPUUtilization --dimensions Name=InstanceId,Value="$ID" \
  --statistic Average --period 300 --evaluation-periods 2 \
  --threshold 80 --comparison-operator GreaterThanThreshold

echo "Instance: $ID"
echo "Connect:  aws ssm start-session --target $ID"
aws ec2 describe-instances --instance-ids "$ID" --query 'Reservations[0].Instances[0].PublicIpAddress' --output text
