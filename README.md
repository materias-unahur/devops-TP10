# TP10 — Kubernetes avanzado: Helm + Ingress

## Objetivo

Desplegar la aplicación de notas usando un Helm Chart propio e Ingress.

## Entorno utilizado

El trabajo fue realizado en una VM Ubuntu con K3s. Se utilizó Helm para empaquetar los manifiestos Kubernetes y NGINX Ingress Controller para exponer la aplicación.

## Estructura del proyecto

```text
devops-TP10/
├── devops-portfolio/
│   ├── Chart.yaml
│   ├── values.yaml
│   └── templates/
│       ├── _helpers.tpl
│       ├── secret.yaml
│       ├── configmap.yaml
│       ├── frontend-configmap.yaml
│       ├── postgres.yaml
│       ├── backend.yaml
│       ├── frontend.yaml
│       ├── ingress.yaml
│       └── NOTES.txt
├── values-dev.yaml
├── values-prod.yaml
├── scripts/
│   └── verificar.sh
└── docs/
    └── namespace-version-original.yaml
