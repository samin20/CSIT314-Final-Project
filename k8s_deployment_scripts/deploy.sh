#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

echo "Checking configuration files..."

for file in *.yaml; do
    test -s "$file"
    echo "Checked: $file"
done

echo "Starting Minikube..."
minikube start
kubectl config use-context minikube

echo "Deploying MySQL..."
kubectl apply -f pv.yaml
kubectl apply -f mysql-configmap.yaml -f mysql-secret.yaml -f mysql-pvc.yaml
kubectl apply -f mysql-deployment.yaml -f mysql-service.yaml

echo "Deploying Nexus..."
kubectl apply -f nexus-deployment.yaml -f nexus-service.yaml

echo "Deploying Jenkins..."
kubectl apply -f jenkins-deployment.yaml -f jenkins-service.yaml

kubectl apply -f network-policy.yaml

echo "Building webapp image..."
minikube image build -t spring-boot-manual:1 -f ../Dockerfile.manual ..

echo "Deploying webapp..."
kubectl apply -f webapp-deployment.yaml -f service.yaml

echo "Verifying deployments..."
kubectl rollout status deployment/mysql
kubectl rollout status deployment/nexus
kubectl rollout status deployment/jenkins
kubectl rollout status deployment/webapp

echo "Checking Kubernetes resources..."
kubectl get configmap,secret,pv,pvc,deployment,pods,svc

echo "All deployments completed successfully!"
