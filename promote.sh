#!/bin/sh
# Usage: ./promote.sh dev test
set -e
git pull
TAG=$(sed -n 's/.*newTag: *//p' deploy/overlays/$1/kustomization.yaml | tr -d "\"'")
sed -i '' "s/newTag: .*/newTag: \"$TAG\"/" deploy/overlays/$2/kustomization.yaml
git commit -m "Promote web:$TAG from $1 to $2" deploy/overlays/$2/kustomization.yaml
git push
