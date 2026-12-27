#!/usr/bin/env bash
set -euo pipefail

phase="${1:-baseline}"

case "$phase" in
  baseline|restrict-home|deny-home|final) ;;
  *) echo "Invalid phase"; exit 1 ;;
esac

apply_rules() {
  docker compose exec -T "$1" sh -s -- "$2" "$phase" <<'RULES'
set -eu

role="$1"
phase="$2"

HOME_IP="172.30.44.30"
SERVER_A="172.30.44.10"
SERVER_B="172.30.44.20"

iptables -N LAB_NACL 2>/dev/null || true
iptables -N LAB_SG 2>/dev/null || true

while iptables -C INPUT -j LAB_NACL 2>/dev/null; do
  iptables -D INPUT -j LAB_NACL
done

while iptables -C INPUT -j LAB_SG 2>/dev/null; do
  iptables -D INPUT -j LAB_SG
done

iptables -F LAB_NACL
iptables -F LAB_SG

# NACL deny rule precedes security group evaluation.
if [ "$role" = "a" ]; then
  case "$phase" in
    deny-home|final)
      iptables -A LAB_NACL -s "$HOME_IP" -j DROP
      ;;
  esac
fi

iptables -A LAB_NACL -j RETURN

# Security group stateful return traffic.
iptables -A LAB_SG -i lo -j ACCEPT
iptables -A LAB_SG \
  -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT

# SSH from the simulated trusted client.
iptables -A LAB_SG -p tcp --dport 22 \
  -s "$HOME_IP" -j ACCEPT

if [ "$role" = "a" ]; then
  if [ "$phase" = "baseline" ]; then
    iptables -A LAB_SG -p tcp --dport 80 -j ACCEPT
  else
    iptables -A LAB_SG -p tcp --dport 80 \
      -s "$HOME_IP" -j ACCEPT
  fi

  if [ "$phase" = "final" ]; then
    iptables -A LAB_SG -p icmp -s "$SERVER_B" -j ACCEPT
  fi
else
  if [ "$phase" = "final" ]; then
    iptables -A LAB_SG -p tcp --dport 80 \
      -s "$SERVER_A" -j ACCEPT
  else
    iptables -A LAB_SG -p tcp --dport 80 -j ACCEPT
  fi

  iptables -A LAB_SG -p icmp -s "$SERVER_A" -j ACCEPT
fi

iptables -A LAB_SG -j DROP

iptables -I INPUT 1 -j LAB_SG
iptables -I INPUT 1 -j LAB_NACL

echo "Server $role: $phase configured"
iptables -S LAB_NACL
iptables -S LAB_SG
RULES
}

apply_rules server-a a
apply_rules server-b b
