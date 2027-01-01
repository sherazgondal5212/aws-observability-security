#!/usr/bin/env bash
# Run in CloudShell, same region as create-ec2.sh
set -uo pipefail
NAME=obs-sec-lab
export AWS_DEFAULT_REGION=${AWS_REGION:-us-east-1}
IDS=$(aws ec2 describe-instances --filters Name=tag:Name,Values=$NAME \
  Name=instance-state-name,Values=pending,running,stopping,stopped \
  --query 'Reservations[].Instances[].InstanceId' --output text)
if [ -n "$IDS" ]; then
  aws ec2 terminate-instances --instance-ids $IDS >/dev/null
  aws ec2 wait instance-terminated --instance-ids $IDS
fi
aws cloudwatch delete-alarms --alarm-names $NAME-high-cpu
aws ec2 delete-security-group --group-name $NAME
aws iam remove-role-from-instance-profile --instance-profile-name $NAME --role-name $NAME
aws iam delete-instance-profile --instance-profile-name $NAME
for P in AmazonSSMManagedInstanceCore CloudWatchAgentServerPolicy CloudWatchReadOnlyAccess; do
  aws iam detach-role-policy --role-name $NAME --policy-arn arn:aws:iam::aws:policy/$P
done
aws iam delete-role --role-name $NAME
