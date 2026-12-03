#!/usr/bin/env bash
# Real-AWS evidence: SSH (EC2 Instance Connect, throwaway key) into the public server and look around.
set -u
source "$(dirname "$0")/eic.sh"
OUT=$TF_OUTPUTS; PUB=$(jq -r .public_instance_id.value $OUT); PRV=$(jq -r .private_instance_id.value $OUT)
echo "--- instances (state, subnet, public IP)"
aws ec2 describe-instances --instance-ids $PUB $PRV --query 'Reservations[].Instances[].[Tags[?Key==`Name`]|[0].Value,State.Name,SubnetId,PrivateIpAddress,PublicIpAddress||`none`]' --output table
wait_ssh $PUB || exit 1
echo "--- ssh into NextWork Public Server"
eic_ssh $PUB 'echo "hello from $(hostname) / $(cat /etc/os-release | grep PRETTY | cut -d= -f2)"; curl -s -o /dev/null -w "curl https://example.com -> HTTP %{http_code}\n" --max-time 10 https://example.com'
