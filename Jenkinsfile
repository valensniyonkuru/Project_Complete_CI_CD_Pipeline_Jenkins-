pipeline {
    agent any
    
    environment {
        // Docker Hub credentials (configure in Jenkins)
        DOCKER_REGISTRY = 'docker.io'
        DOCKER_IMAGE_NAME = 'your-dockerhub-username/cicd-pipeline-app'
        DOCKER_CREDENTIALS_ID = 'registry_creds'
        
        // EC2 deployment
        EC2_HOST = 'your-ec2-public-ip'
        EC2_USER = 'ec2-user'
        EC2_SSH_CREDENTIALS_ID = 'ec2_ssh'
        
        // Application settings
        APP_PORT = '3000'
        CONTAINER_NAME = 'cicd-app'
        
        // Build info
        BUILD_TAG = "${env.BUILD_NUMBER}"
        IMAGE_TAG = "${env.BUILD_NUMBER}"
    }
    
    stages {
        stage('Checkout') {
            steps {
                echo 'Checking out source code...'
                checkout scm
                sh 'git rev-parse --short HEAD > .git/commit-id'
                script {
                    env.GIT_COMMIT_SHORT = readFile('.git/commit-id').trim()
                }
                echo "Git commit: ${env.GIT_COMMIT_SHORT}"
            }
        }
        
        stage('Install Dependencies') {
            steps {
                echo 'Installing Node.js dependencies...'
                sh '''
                    node --version
                    npm --version
                    npm ci
                '''
            }
        }
        
        stage('Run Unit Tests') {
            steps {
                echo 'Running unit tests...'
                sh 'npm test'
            }
            post {
                always {
                    echo 'Test stage completed'
                }
                success {
                    echo 'All tests passed successfully!'
                }
                failure {
                    echo 'Tests failed. Pipeline will be aborted.'
                    error('Unit tests failed')
                }
            }
        }
        
        stage('Build Docker Image') {
            steps {
                echo 'Building Docker image...'
                script {
                    dockerImage = docker.build("${DOCKER_IMAGE_NAME}:${IMAGE_TAG}")
                    // Also tag as latest
                    sh "docker tag ${DOCKER_IMAGE_NAME}:${IMAGE_TAG} ${DOCKER_IMAGE_NAME}:latest"
                }
                echo "Docker image built: ${DOCKER_IMAGE_NAME}:${IMAGE_TAG}"
            }
        }
        
        stage('Push to Registry') {
            steps {
                echo 'Pushing Docker image to registry...'
                script {
                    docker.withRegistry('https://index.docker.io/v1/', DOCKER_CREDENTIALS_ID) {
                        dockerImage.push("${IMAGE_TAG}")
                        dockerImage.push("latest")
                    }
                }
                echo "Image pushed: ${DOCKER_IMAGE_NAME}:${IMAGE_TAG}"
            }
        }
        
        stage('Deploy to EC2') {
            steps {
                echo 'Deploying application to EC2...'
                sshagent(credentials: [EC2_SSH_CREDENTIALS_ID]) {
                    sh """
                        ssh -o StrictHostKeyChecking=no ${EC2_USER}@${EC2_HOST} '
                            # Pull latest image
                            docker pull ${DOCKER_IMAGE_NAME}:${IMAGE_TAG}
                            
                            # Stop and remove old container if exists
                            docker stop ${CONTAINER_NAME} 2>/dev/null || true
                            docker rm ${CONTAINER_NAME} 2>/dev/null || true
                            
                            # Run new container
                            docker run -d \
                                --name ${CONTAINER_NAME} \
                                -p ${APP_PORT}:3000 \
                                --restart unless-stopped \
                                ${DOCKER_IMAGE_NAME}:${IMAGE_TAG}
                            
                            # Wait for container to be healthy
                            echo "Waiting for application to be ready..."
                            sleep 10
                            
                            # Health check
                            curl -f http://localhost:${APP_PORT}/health || exit 1
                            
                            echo "Deployment successful!"
                        '
                    """
                }
            }
        }
        
        stage('Cleanup') {
            steps {
                echo 'Cleaning up old Docker images...'
                sshagent(credentials: [EC2_SSH_CREDENTIALS_ID]) {
                    sh """
                        ssh -o StrictHostKeyChecking=no ${EC2_USER}@${EC2_HOST} '
                            # Remove dangling images
                            docker image prune -f
                            
                            # Keep only last 3 images
                            docker images ${DOCKER_IMAGE_NAME} --format "{{.ID}}" | tail -n +4 | xargs -r docker rmi -f 2>/dev/null || true
                            
                            echo "Cleanup completed"
                        '
                    """
                }
                // Clean workspace
                echo 'Cleaning Jenkins workspace...'
                sh 'rm -rf node_modules coverage'
            }
        }
        
        stage('Verify Deployment') {
            steps {
                echo 'Verifying deployment...'
                sshagent(credentials: [EC2_SSH_CREDENTIALS_ID]) {
                    sh """
                        ssh -o StrictHostKeyChecking=no ${EC2_USER}@${EC2_HOST} '
                            echo "=== Running Containers ==="
                            docker ps --filter name=${CONTAINER_NAME}
                            
                            echo "\\n=== Container Logs (last 20 lines) ==="
                            docker logs --tail 20 ${CONTAINER_NAME}
                            
                            echo "\\n=== Health Check ==="
                            curl -s http://localhost:${APP_PORT}/health | jq .
                        '
                    """
                }
                echo "Application is accessible at: http://${EC2_HOST}:${APP_PORT}"
            }
        }
    }
    
    post {
        always {
            echo "Pipeline completed with status: ${currentBuild.result}"
            // Clean local Docker images
            sh """
                docker rmi ${DOCKER_IMAGE_NAME}:${IMAGE_TAG} 2>/dev/null || true
                docker rmi ${DOCKER_IMAGE_NAME}:latest 2>/dev/null || true
            """
        }
        success {
            echo '✅ Pipeline executed successfully!'
            echo "Application URL: http://${EC2_HOST}:${APP_PORT}"
        }
        failure {
            echo '❌ Pipeline failed. Check logs for details.'
        }
    }
}
