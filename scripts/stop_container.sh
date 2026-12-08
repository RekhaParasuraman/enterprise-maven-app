#!/bin/bash
set -e

docker stop enterprise-payment 2>/dev/null || true
docker rm enterprise-payment 2>/dev/null || true
