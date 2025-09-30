#!/bin/bash

set -e

if [ -z "$1" ]; then
  echo "Usage: $0 <service-name> <requests-per-second> <duration>"
  exit 1
fi

SERVICE_NAME=$1
RPS=$2
DURATION=$3

hey -q $RPS -z $DURATION http://$SERVICE_NAME
