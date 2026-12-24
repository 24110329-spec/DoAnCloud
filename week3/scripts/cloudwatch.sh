#!/usr/bin/env bash
set -euo pipefail

REGION="${AWS_REGION:-us-east-1}"
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text | tr -d '[:space:]')

RAW_IDS=$(aws ec2 describe-instances \
  --region "$REGION" \
  --filters "Name=tag:Project,Values=HPC-MPI-Cluster" "Name=instance-state-name,Values=pending,running,stopping,stopped" \
  --query "Reservations[].Instances[].InstanceId" \
  --output text)

read -r -a INSTANCES <<< "$(echo "$RAW_IDS" | tr -d '\r\n' | xargs)"

if [ "${#INSTANCES[@]}" -eq 0 ]; then
  echo "No instances found with tag Project=HPC-MPI-Cluster"
  exit 1
fi

echo "Found instances (${#INSTANCES[@]}): ${INSTANCES[*]}"
echo "Note: Detailed monitoring (ec2:MonitorInstances) is blocked by Learner Lab policy; using Basic Monitoring."

EFS_ID=$(aws efs describe-file-systems --region "$REGION" \
  --query "FileSystems[?Tags[?Key=='Project' && Value=='HPC-MPI-Cluster']].FileSystemId | [0]" \
  --output text | tr -d '[:space:]')

WIDGETS='['
IDX=0
for ID in "${INSTANCES[@]}"; do
  ID=$(echo "$ID" | tr -d '[:space:]')
  Y=$(( (IDX / 2) * 6 ))
  X=$(( (IDX % 2) * 12 ))
  WIDGETS+=$(cat <<WEOF
{
  "type":"metric","x":${X},"y":${Y},"width":12,"height":6,
  "properties":{
    "region":"${REGION}",
    "title":"Node ${ID} - CPU & Status",
    "metrics":[
      ["AWS/EC2","CPUUtilization","InstanceId","${ID}"],
      ["AWS/EC2","StatusCheckFailed","InstanceId","${ID}"]
    ],
    "period":60,"stat":"Average"
  }
},
{
  "type":"metric","x":${X},"y":$((Y+6)),"width":12,"height":6,
  "properties":{
    "region":"${REGION}",
    "title":"Node ${ID} - NetworkIn/Out",
    "metrics":[
      ["AWS/EC2","NetworkIn","InstanceId","${ID}"],
      ["AWS/EC2","NetworkOut","InstanceId","${ID}"]
    ],
    "period":60,"stat":"Average"
  }
},
WEOF
)

  aws cloudwatch put-metric-alarm \
    --region "$REGION" \
    --alarm-name "hpc-status-${ID}" \
    --namespace "AWS/EC2" \
    --metric-name "StatusCheckFailed" \
    --dimensions "Name=InstanceId,Value=${ID}" \
    --statistic Maximum \
    --period 60 \
    --evaluation-periods 2 \
    --threshold 1 \
    --comparison-operator GreaterThanOrEqualToThreshold \
    --treat-missing-data notBreaching

  aws cloudwatch put-metric-alarm \
    --region "$REGION" \
    --alarm-name "hpc-idle-stop-${ID}" \
    --namespace "AWS/EC2" \
    --metric-name "CPUUtilization" \
    --dimensions "Name=InstanceId,Value=${ID}" \
    --statistic Average \
    --period 300 \
    --evaluation-periods 3 \
    --threshold 5 \
    --comparison-operator LessThanThreshold \
    --alarm-actions "arn:aws:automate:${REGION}:ec2:stop" \
    --treat-missing-data notBreaching

  IDX=$((IDX + 1))
done

if [ -n "$EFS_ID" ] && [ "$EFS_ID" != "None" ]; then
  WIDGETS+=$(cat <<EEOF
{
  "type":"metric","x":0,"y":24,"width":24,"height":6,
  "properties":{
    "region":"${REGION}",
    "title":"EFS ${EFS_ID} - IO & ClientConnections",
    "metrics":[
      ["AWS/EFS","TotalIOBytes","FileSystemId","${EFS_ID}"],
      ["AWS/EFS","ClientConnections","FileSystemId","${EFS_ID}"]
    ],
    "period":60,"stat":"Sum"
  }
},
EEOF
)
fi

WIDGETS="${WIDGETS%,}]"
BODY=$(printf '{"widgets":%s}' "$WIDGETS")

aws cloudwatch put-dashboard \
  --region "$REGION" \
  --dashboard-name "HPC-MPI" \
  --dashboard-body "$BODY"

echo "Dashboard HPC-MPI updated for account ${ACCOUNT_ID}."
