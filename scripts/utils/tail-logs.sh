#!/bin/bash

set -e

if [ -z "$1" ]; then
  echo "Usage: $0 <deployment-name>"
  exit 1
fi

DEPLOYMENT_NAME=$1

kubectl logs -f deployment/$DEPLOYMENT_NAME
