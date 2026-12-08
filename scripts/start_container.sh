#!/bin/bash
set -e

AWS_REGION="us-west-2"
REGISTRY="847564369460.dkr.ecr.us-west-2.amazonaws.com"
IMAGE_FILE="/opt/enterprise-maven-app/image-uri.txt"

ECR_IMAGE=$(cat "$IMAGE_FILE")

aws ecr get-login-password --region "$AWS_REGION" |
  docker login --username AWS --password-stdin "$REGISTRY"

docker pull "$ECR_IMAGE"

docker run -d --name enterprise-payment "$ECR_IMAGE"
