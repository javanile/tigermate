#!/usr/bin/env bash
set -e

echo "Deploy: $1"

variables=$(awk '/\\$/ { sub(/\\$/,""); printf "%s",$0; next } 1' .hosts | grep "^crm=$1 " | head -n1)

if [ -z "$variables" ]; then
    echo "No such host: $1"
    exit 1
fi

for variable in $variables; do
  declare "$variable"
done

sshpass -p "${ssh_password}" \
  ssh -o StrictHostKeyChecking=no \
      -o UserKnownHostsFile=/dev/null \
      "${ssh_user}@${ssh_host}" \
      -p "${ssh_port:-22}" \
      bash -s -- "${variables}" "force=${2:-0}" < <(cat contrib/sync.sh contrib/apply.sh)
