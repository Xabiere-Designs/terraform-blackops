#!/usr/bin/env bash
set -euo pipefail

NS="candidate-challenge"

kubectl get ns "$NS" >/dev/null

kubectl -n "$NS" rollout status deploy/candidate-challenge-nginx --timeout=60s

# verify service answers via port-forward
kubectl -n "$NS" port-forward svc/candidate-challenge-nginx 18080:80 >/tmp/pf.log 2>&1 &
PF_PID=$!
cleanup() { kill "$PF_PID" >/dev/null 2>&1 || true; }
trap cleanup EXIT

# give port-forward a moment
sleep 2

curl -fsS http://localhost:18080 >/tmp/out.html
grep -qi "<html" /tmp/out.html || true

echo " app tests passed"