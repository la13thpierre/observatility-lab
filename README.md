# Observability Lab

Monitoring, alerting and autoscaling for a small URL shortener running on a local Kubernetes cluster (kind). The app comes from my [CI/CD pipeline project](https://github.com/la13thpierre/Cicd-pipeline).

## What it does

- Prometheus scrapes the app's `/metrics` endpoint every 15 seconds.
- A Grafana dashboard shows requests per second, error rate and p95 latency.
- An alert fires when fewer than 2 app pods are available.
- A Horizontal Pod Autoscaler adds pods when CPU goes over 50%.
- The whole lab rebuilds with one command: `./setup.sh`.

## Dashboard

Three panels, shown here during a load test of up to about 90 requests per second, with a second loop hitting a missing page to produce errors.

![Dashboard](docs/dashboard.png)

## Autoscaling

Under load the autoscaler took the app from 2 to 5 pods and CPU settled at 37% of the 50% target.

![Autoscaling](docs/autoscaling.png)

## Alerting

I scaled the app to 0 on purpose. `ShortenerPodsDown` went from Pending to Firing within about two minutes.

![Alert firing](docs/alert-firing.png)

## Metrics in Prometheus

![Explore](docs/explore.png)

## How it fits together

- The app (Node/Express) exposes `/metrics` using `prom-client`. The change went through the CI/CD pipeline.
- `k8s/servicemonitor.yaml` tells Prometheus to scrape the app.
- `k8s/alert.yaml` holds the alert rule.
- `k8s/hpa.yaml` holds the autoscaler.
- `dashboards/url-shortener.json` is the dashboard saved as code.
- `values.yaml` keeps the Prometheus install small.

## Rebuild it

Needs Docker, kind, kubectl and Helm.

    ./setup.sh

## Stack

Kubernetes (kind), Helm, Prometheus, Grafana, Alertmanager, metrics-server, Node.js.

## What I learned

- Counters only go up, so `rate()` turns them into requests per second.
- Label metrics by route pattern, not the real URL, or each short link creates a new series.
- An autoscaler measures CPU against the request you set, so the app needs a CPU request.
- Dashboards built in the UI are lost when the cluster is rebuilt, so I saved mine as JSON.