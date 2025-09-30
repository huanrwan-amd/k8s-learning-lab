#!/bin/bash

set -e

helm install ingress-nginx ingress-nginx/ingress-nginx --namespace ingress-nginx --create-namespace
