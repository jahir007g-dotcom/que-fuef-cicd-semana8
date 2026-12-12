#!/usr/bin/env bash
set -euo pipefail
for d in postgres core r4 r5 prometheus grafana; do kubectl rollout status deployment/$d --timeout=240s; done
kubectl get deployment,pod -o wide
kubectl port-forward svc/core 18080:3000 > /tmp/qf-core-pf.log 2>&1 & a=$!
kubectl port-forward svc/prometheus 19090:9090 >/tmp/qf-prom-pf.log 2>&1 & b=$!
kubectl port-forward svc/grafana 13000:3000 >/tmp/qf-graf-pf.log 2>&1 & c=$!
trap 'kill $a $b $c 2>/dev/null || true' EXIT
sleep 3
H='x-lab-key: qf-kind-lab-only'
intent="lab-$(date +%s)-$RANDOM"
body=$(jq -nc --arg intent "$intent" '{intent:$intent,amount:20000}')
o=$(curl -fsS -H "$H" -H 'Content-Type: application/json' -d "$body" http://127.0.0.1:18080/orders)
id=$(jq -r .id <<<"$o")
r=$(curl -fsS -H "$H" -H 'Content-Type: application/json' -d "$body" http://127.0.0.1:18080/orders)
test "$(jq -r .id <<<"$r")" = "$id"
test "$(jq -r .fee <<<"$r")" = "200"
for n in $(seq 1 30); do r=$(curl -fsS -H "$H" http://127.0.0.1:18080/orders/$id); if jq -e '.status=="pagada" and .notified==true' <<<"$r" >/dev/null; then break; fi; sleep 2; done
jq -e '.status=="pagada" and .notified==true and .evidence!=null' <<<"$r" >/dev/null
echo 'HECHO: orden única, abono y aviso del laboratorio [SIMULADO]'
echo "$r" | jq '{id,status,fee,notified,evidence}'
pod=$(kubectl get pods -l app=core -o jsonpath='{.items[0].metadata.name}')
kubectl delete pod "$pod" --wait=true
kubectl rollout status deployment/core --timeout=180s
# port-forward may have targeted deleted pod; reconnect.
kill "$a" 2>/dev/null || true
kubectl port-forward svc/core 18080:3000 >/tmp/qf-core-pf.log 2>&1 & a=$!
sleep 3
curl -fsS -H "$H" http://127.0.0.1:18080/orders/$id | jq -e '.status=="pagada" and .notified==true'
echo 'HECHO: eliminación y reposición de un pod, orden persiste; no es prueba de caída de nodo'
for n in $(seq 1 20); do if curl -fsS 'http://127.0.0.1:19090/api/v1/query?query=qf_lab_paid' | jq -e '.data.result[0].value[1]|tonumber>=1' >/dev/null; then break; fi; sleep 3; done
curl -fsS 'http://127.0.0.1:19090/api/v1/query?query=qf_lab_paid' | jq -e '.data.result[0].value[1]|tonumber>=1'
curl -fsS http://127.0.0.1:13000/api/health | jq -e '.database=="ok"'
curl -fsS http://127.0.0.1:13000/api/dashboards/uid/qf-lab | jq -e '.dashboard.uid=="qf-lab" and (.dashboard.panels|length)==6'
echo 'HECHO: Prometheus obtuvo métricas y Grafana cargó el dashboard provisionado'
kubectl get deployments,pods
