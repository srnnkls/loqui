#!/usr/bin/env bash
for variable in $(git rev-parse --local-env-vars) GIT_CEILING_DIRECTORIES GIT_NAMESPACE; do
  unset "${variable}"
done
