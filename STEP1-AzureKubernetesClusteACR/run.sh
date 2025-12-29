#!/usr/bin/env bash

# Usage: ./run.sh <env-folder> [terraform-command] [extra args...]
# Example: ./run.sh aks1 plan
# Example: ./run.sh aks1 apply

set -euo pipefail

ENV="${1:-}"
CMD="${2:-plan}"     # Default command is `plan`
shift 2 || true      # Shift off ENV and CMD, leave extra args

ENV_DIR="./setups/$ENV"
# Validate env folder
if [[ -z "$ENV_DIR" || ! -d "$ENV_DIR" ]]; then
  echo "Usage: $0 <env-folder> [terraform-command] [args...]"
  echo "Error: Folder '$ENV_DIR' does not exist."
  exit 1
fi


TF_VARS="$ENV_DIR/terraform.tfvars"
TF_STATE="$ENV_DIR/terraform.tfstate"
TF_DATA_DIR="$ENV_DIR/.tfdata"
PLAN_DIR="plans/$ENV"
PLAN_FILE="$PLAN_DIR/plan.tfplan"

# Check tfvars file exists
if [[ ! -f "$TF_VARS" ]]; then
  echo "Missing tfvars file: $TF_VARS"
  exit 1
fi

# Create required directories
mkdir -p "$PLAN_DIR" "$TF_DATA_DIR"

# Export TF working directory to avoid .terraform conflicts
export TF_DATA_DIR

# Init with backend pointing to the state file in the env folder
terraform -chdir=. init -reconfigure \
  -backend-config="path=$TF_STATE" \
  > /dev/null

# Handle commands
case "$CMD" in
  plan)
    echo "Running terraform plan and saving to $PLAN_FILE"
    terraform -chdir=. plan \
      -var-file="$TF_VARS" \
      -out="$PLAN_FILE" \
      "${@}"
    ;;

  apply)
    if [[ ! -f "$PLAN_FILE" ]]; then
      echo "Error: Plan file '$PLAN_FILE' not found. Run './run.sh $ENV plan' first."
      exit 1
    fi
    echo "Applying plan from $PLAN_FILE"
    terraform -chdir=. apply "$PLAN_FILE" "${@}"
    ;;

  destroy)
    echo "Running terraform destroy"
    terraform -chdir=. destroy \
      -var-file="$TF_VARS" \
      "${@}"
    ;;

  *)
    echo "Running custom terraform command: $CMD"
    terraform -chdir=. "$CMD" "${@}"
    ;;
esac

