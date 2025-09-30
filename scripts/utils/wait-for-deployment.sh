#!/bin/bash

set -e

if [ -z "$1" ]; then
  echo "Usage: $0 <deployment-name>"
  exit 1
fi

DEPLOYMENT_NAME=$1

while [[ $(kubectl get deployment $DEPLOYMENT_NAME -o 'jsonpath={.status.readyReplicas}') != $(kubectl get deployment $DEPLOYMENT_NAME -o 'jsonpath={.spec.replicas}') ]]; do
  echo "Waiting for deployment $DEPLOYMENT_NAME to be ready..."
  sleep 5
done

echo "Deployment $DEPLOYMENT_NAME is ready."
