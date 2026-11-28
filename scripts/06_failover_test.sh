#!/bin/bash
# 06_failover_test.sh — run on rhel-node1 (server) as root
set -euo pipefail

echo "==> current pods"
kubectl get pods -o wide

POD=$(kubectl get pods -l app=status-app -o jsonpath='{.items[0].name}')
echo "==> deleting pod: $POD"
START=$(date +%s)
kubectl delete pod "$POD"

echo "==> waiting for replacement (timeout 60s)"
kubectl rollout status deployment/status-app --timeout=60s
END=$(date +%s)
echo "Recovery time: $((END-START))s"

echo "==> final state"
kubectl get pods -o wide
echo "==> app response"
curl -s http://localhost:30080/ || true
echo
echo "DONE. Record recovery time in test log."
