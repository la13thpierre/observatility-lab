#!/bin/bash
set -e
kind delete cluster --name lab || true
kind create cluster --name lab
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
kubectl create namespace monitoring
helm install monitoring prometheus-community/kube-prometheus-stack -n monitoring -f values.yaml --wait --timeout 10m
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
kubectl patch -n kube-system deployment metrics-server --type=json -p '[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]'
kubectl apply -f k8s/
kubectl create configmap url-shortener-dashboard -n monitoring --from-file=dashboards/url-shortener.json
kubectl label configmap url-shortener-dashboard -n monitoring grafana_dashboard=1
