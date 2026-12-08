#!/bin/bash
set -e

sleep 3

EXIT_CODE=$(docker inspect -f '{{.State.ExitCode}}' enterprise-payment)

if [ "$EXIT_CODE" != "0" ]; then
  echo "Application failed. Exit code: $EXIT_CODE"
  docker logs enterprise-payment
  exit 1
fi

if ! docker logs enterprise-payment 2>&1 | grep -q "Payment successful"; then
  echo "Expected application output not found"
  docker logs enterprise-payment
  exit 1
fi

echo "Application validation successful"
docker logs enterprise-payment
