#!/bin/bash

set -uo pipefail

NS="devops-portfolio"
RELEASE="mi-app"
ERRORS=0

ok()   { echo "  [OK]   $1"; }
fail() { echo "  [FAIL] $1"; ERRORS=$((ERRORS+1)); }

echo "=== Verificación Helm + Ingress — TP10 ==="
echo ""

echo "--- Helm release ---"
if helm status "$RELEASE" -n "$NS" &>/dev/null; then
    STATUS=$(helm status "$RELEASE" -n "$NS" | grep STATUS | awk '{print $2}')
    [ "$STATUS" = "deployed" ] && ok "Release $RELEASE → $STATUS" || fail "Release $RELEASE → $STATUS"
else
    fail "Release $RELEASE no encontrado"
fi

echo ""
echo "--- Pods ---"
kubectl get pods -n "$NS" --no-headers 2>/dev/null | while read line; do
    NAME=$(echo "$line" | awk '{print $1}')
    READY=$(echo "$line" | awk '{print $2}')
    STATUS=$(echo "$line" | awk '{print $3}')
    [ "$STATUS" = "Running" ] && ok "$NAME → $STATUS ($READY)" || fail "$NAME → $STATUS"
done

echo ""
echo "--- Deployments ---"
kubectl get deployments -n "$NS" --no-headers 2>/dev/null | while read line; do
    NAME=$(echo "$line" | awk '{print $1}')
    READY=$(echo "$line" | awk '{print $2}')
    ok "$NAME → $READY"
done

echo ""
echo "--- Services ---"
kubectl get svc -n "$NS" --no-headers 2>/dev/null | while read line; do
    NAME=$(echo "$line" | awk '{print $1}')
    TYPE=$(echo "$line" | awk '{print $2}')
    PORT=$(echo "$line" | awk '{print $5}')
    ok "$NAME → $TYPE ($PORT)"
done

echo ""
echo "--- Ingress ---"
kubectl get ingress -n "$NS" --no-headers 2>/dev/null | while read line; do
    NAME=$(echo "$line" | awk '{print $1}')
    HOST=$(echo "$line" | awk '{print $3}')
    ok "$NAME → host: $HOST"
done

echo ""
echo "--- PVC ---"
kubectl get pvc -n "$NS" --no-headers 2>/dev/null | while read line; do
    NAME=$(echo "$line" | awk '{print $1}')
    STATUS=$(echo "$line" | awk '{print $2}')
    SIZE=$(echo "$line" | awk '{print $4}')
    [ "$STATUS" = "Bound" ] && ok "$NAME → $STATUS ($SIZE)" || fail "$NAME → $STATUS"
done

echo ""
echo "--- Healthcheck por Ingress ---"
CODE=$(curl -s -o /dev/null -w "%{http_code}" \
  -H "Host: devops-portfolio.local" \
  --max-time 5 \
  "http://localhost:30081/" 2>/dev/null || echo "000")

[ "$CODE" = "200" ] && ok "/ → HTTP $CODE" || fail "/ → HTTP $CODE"

CODE_HEALTH=$(curl -s -o /dev/null -w "%{http_code}" \
  -H "Host: devops-portfolio.local" \
  --max-time 5 \
  "http://localhost:30081/health" 2>/dev/null || echo "000")

[ "$CODE_HEALTH" = "200" ] && ok "/health → HTTP $CODE_HEALTH" || fail "/health → HTTP $CODE_HEALTH"

echo ""
[ "$ERRORS" -eq 0 ] && echo "TP10 OK — todos los checks pasaron" || echo "$ERRORS checks fallaron"
