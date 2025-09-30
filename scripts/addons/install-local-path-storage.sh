#!/bin/bash

set -e

kubectl apply -k "github.com/kubernetes-sigs/local-path-provisioner//kustomize"
