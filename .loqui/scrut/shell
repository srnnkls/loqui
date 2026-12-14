#!/bin/bash
# scrut's shell for each block: bash without the variables that point git at another repository.
for variable in $(git rev-parse --local-env-vars) GIT_CEILING_DIRECTORIES GIT_NAMESPACE; do
  unset "${variable}"
done
exec /bin/bash "$@"
