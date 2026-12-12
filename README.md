# Que Fuef v3 FINAL — Laboratorio de arquitectura UIDE

Esta rama separada complementa la aplicación web https://que-fuef-final.vercel.app. No es el código fuente completo de la web Vercel. La rama main conserva la práctica original. Todo cliente, monto, socio y pago es [SIMULADO].

- `lab/`: núcleo PostgreSQL y trabajadores R4/R5 que se comunican por HTTP; solo núcleo tiene credenciales DB.
- `lab/k8s.json`: 3/2/1 réplicas, más PostgreSQL, Prometheus y Grafana; kind de un nodo. No demuestra caída de nodo ni alta disponibilidad de DB.
- `lab/smoke.sh`: comprueba deduplicación, flujo de abono/aviso, persistencia al borrar un pod del núcleo y panel Grafana.
- GitHub Actions: ejecuta laboratorio en runner efímero público, no un clúster comercial. Comprueba el estado real en Actions; no se declara éxito sin ejecución verde.
- La web serverless usa Blob privado, no este clúster. Son dos entornos de evidencia. OAuth2, KMS, WORM, blue-green y reglas regulatorias definitivas siguen pendientes.

## Ejecutar localmente
Requisitos Docker, kind, kubectl, curl, jq y acceso a Docker Hub. Desde raíz: `docker build -t qf-lab:3.0 lab && kind create cluster --name qf-lab && kind load docker-image qf-lab:3.0 --name qf-lab && kubectl apply -f lab/k8s.json && bash lab/smoke.sh`. Para mirar Grafana: `kubectl port-forward svc/grafana 3001:3000`, http://localhost:3001 (solo demo local, acceso anónimo viewer). Limpiar: `kind delete cluster --name qf-lab`. No usar credenciales reales.

## Licencias
Node.js MIT (y avisos de dependencias), PostgreSQL PostgreSQL License, Kubernetes y kind Apache-2.0, Prometheus Apache-2.0, Grafana OSS AGPL-3.0, pg MIT, Swagger UI Apache-2.0. GitHub Actions y Vercel: términos de sus servicios. Código del laboratorio: MIT. Versiones/imágenes declaradas en manifiesto; verificar licencias transitivas antes de distribución comercial.

## Bitácora 12 dic 2026
v1.2 y v2.0 preservadas. v3 añade Swagger, centro ADR, consentimiento revocable; infraestructura lab separada. Esta revisión no sustituye los ADR originales ni la matriz financiera; actualización de documento pendiente.
