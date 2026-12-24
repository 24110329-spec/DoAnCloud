#!/usr/bin/env bash
set -euo pipefail
REGION="${AWS_REGION:-us-east-1}"
TAG_VAL="HPC-MPI-Cluster"

aws ec2 describe-instances --region "$REGION" \
  --filters "Name=tag:Project,Values=${TAG_VAL}" "Name=instance-state-name,Values=pending,running,stopping,stopped" \
  --query "Reservations[].Instances[].[InstanceId,InstanceType,Placement.AvailabilityZone,State.Name,IamInstanceProfile.Arn,SecurityGroups[*].GroupName]" \
  --output table

aws ec2 describe-security-groups --region "$REGION" --filters "Name=group-name,Values=hpc-node-sg" \
  --query "SecurityGroups[].{GroupId:GroupId,IpPermissions:IpPermissions}" --output json

aws ec2 describe-security-groups --region "$REGION" --filters "Name=group-name,Values=hpc-efs-sg" \
  --query "SecurityGroups[].{GroupId:GroupId,IpPermissions:IpPermissions}" --output json
