#!/bin/bash
# Deployment script for CI/CD Pipeline App
# This script is called by Jenkins during deployment

set -e

# Configuration
IMAGE_NAME="${1:-cicd-pipeline-app}"
IMAGE_TAG="${2:-latest}"
CONTAINER_NAME="${3:-cicd-app}"
APP_PORT="${4:-3000}"

echo "================================"
echo "Deploying Application"
echo "================================"
echo "Image: ${IMAGE_NAME}:${IMAGE_TAG}"
echo "Container: ${CONTAINER_NAME}"
echo "Port: ${APP_PORT}"
echo ""

# Pull latest image
echo "Pulling Docker image..."
docker pull ${IMAGE_NAME}:${IMAGE_TAG}

# Stop and remove old container
echo "Stopping old container..."
docker stop ${CONTAINER_NAME} 2>/dev/null || true
docker rm ${CONTAINER_NAME} 2>/dev/null || true

# Run new container
echo "Starting new container..."
docker run -d \
    --name ${CONTAINER_NAME} \
    -p ${APP_PORT}:3000 \
    --restart unless-stopped \
    -e NODE_ENV=production \
    ${IMAGE_NAME}:${IMAGE_TAG}

# Wait for container to start
echo "Waiting for container to start..."
sleep 5

# Health check
echo "Performing health check..."
MAX_RETRIES=10
RETRY_COUNT=0

while [ $RETRY_COUNT -lt $MAX_RETRIES ]; do
    if curl -f http://localhost:${APP_PORT}/health > /dev/null 2>&1; then
        echo "✅ Health check passed!"
        break
    fi
    RETRY_COUNT=$((RETRY_COUNT + 1))
    echo "Waiting for application to be ready... (${RETRY_COUNT}/${MAX_RETRIES})"
    sleep 3
done

if [ $RETRY_COUNT -eq $MAX_RETRIES ]; then
    echo "❌ Health check failed after ${MAX_RETRIES} attempts"
    echo "Container logs:"
    docker logs ${CONTAINER_NAME}
    exit 1
fi

# Display container info
echo ""
echo "================================"
echo "Deployment Successful!"
echo "================================"
docker ps --filter name=${CONTAINER_NAME} --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
echo ""
echo "Application is running at: http://localhost:${APP_PORT}"
echo ""

# Show recent logs
echo "Recent container logs:"
docker logs --tail 10 ${CONTAINER_NAME}
