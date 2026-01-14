# CI/CD Pipeline Runbook

This runbook provides step-by-step instructions for setting up and operating the complete CI/CD pipeline.

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [AWS EC2 Setup](#aws-ec2-setup)
3. [Jenkins Installation & Configuration](#jenkins-installation--configuration)
4. [Jenkins Credentials Setup](#jenkins-credentials-setup)
5. [Pipeline Configuration](#pipeline-configuration)
6. [Running the Pipeline](#running-the-pipeline)
7. [Verification Steps](#verification-steps)
8. [Troubleshooting](#troubleshooting)
9. [Maintenance](#maintenance)

---

## Prerequisites

### Required Accounts

- ✅ AWS account with EC2 access
- ✅ GitHub account
- ✅ Docker Hub account

### Required Knowledge

- Basic Linux command line
- SSH key management
- Docker fundamentals
- Git basics

### Local Tools (for development)

- Node.js 18+
- Docker Desktop
- Git
- SSH client

---

## AWS EC2 Setup

### Step 1: Launch EC2 Instance

1. **Login to AWS Console**

   - Region: **eu-central-1 (Frankfurt)**

2. **Launch Instance**

   - AMI: **Amazon Linux 2**
   - Instance Type: **t2.medium** (minimum for Jenkins)
   - Storage: **20 GB** minimum

3. **Create/Select Key Pair**

   ```bash
   # Download and secure your key
   chmod 400 your-key.pem
   ```

4. **Configure Security Group**

   Create security group with these inbound rules:

   | Type       | Protocol | Port | Source    | Description     |
   | ---------- | -------- | ---- | --------- | --------------- |
   | SSH        | TCP      | 22   | Your IP   | SSH access      |
   | Custom TCP | TCP      | 8080 | Your IP   | Jenkins UI      |
   | Custom TCP | TCP      | 3000 | 0.0.0.0/0 | Application     |
   | HTTP       | TCP      | 80   | 0.0.0.0/0 | HTTP (optional) |

5. **Launch Instance**
   - Note down the **Public IP** address

### Step 2: Setup EC2 Instance

1. **SSH to EC2**

   ```bash
   ssh -i your-key.pem ec2-user@<EC2-PUBLIC-IP>
   ```

2. **Upload Setup Script**

   ```bash
   # From your local machine
   scp -i your-key.pem scripts/setup-ec2.sh ec2-user@<EC2-PUBLIC-IP>:~
   ```

3. **Run Setup Script**

   ```bash
   chmod +x setup-ec2.sh
   ./setup-ec2.sh
   ```

   This script installs:

   - Docker
   - Git
   - Node.js
   - Java 11
   - Jenkins
   - jq (JSON processor)

4. **Logout and Login Again**

   ```bash
   logout
   ssh -i your-key.pem ec2-user@<EC2-PUBLIC-IP>
   ```

5. **Verify Installation**
   ```bash
   docker --version
   docker ps
   java -version
   sudo systemctl status jenkins
   ```

---

## Jenkins Installation & Configuration

### Step 1: Access Jenkins

1. **Open Jenkins UI**

   ```
   http://<EC2-PUBLIC-IP>:8080
   ```

2. **Get Initial Admin Password**

   ```bash
   sudo cat /var/lib/jenkins/secrets/initialAdminPassword
   ```

3. **Complete Setup Wizard**
   - Enter admin password
   - Install suggested plugins
   - Create admin user
   - Save Jenkins URL

### Step 2: Install Required Plugins

1. **Navigate to**: Manage Jenkins → Manage Plugins → Available

2. **Install these plugins**:

   - ✅ **Pipeline** (usually pre-installed)
   - ✅ **Git Plugin** (usually pre-installed)
   - ✅ **Docker Pipeline**
   - ✅ **SSH Agent Plugin**
   - ✅ **Credentials Binding Plugin**
   - ✅ **Blue Ocean** (optional, better UI)

3. **Restart Jenkins**
   ```bash
   sudo systemctl restart jenkins
   ```

### Step 3: Configure Jenkins

1. **Global Tool Configuration**

   Navigate to: Manage Jenkins → Global Tool Configuration

   **Git**

   - Name: `Default`
   - Path: `git` (auto-detected)

   **Docker**

   - Ensure Docker is available (installed on host)

2. **System Configuration**

   Navigate to: Manage Jenkins → Configure System

   - Set Jenkins URL: `http://<EC2-PUBLIC-IP>:8080`
   - Configure email notifications (optional)

---

## Jenkins Credentials Setup

### Credential 1: Docker Hub Registry Credentials

1. **Navigate to**: Manage Jenkins → Manage Credentials → (global) → Add Credentials

2. **Configure**:
   - **Kind**: Username with password
   - **Scope**: Global
   - **Username**: Your Docker Hub username
   - **Password**: Your Docker Hub password (or access token)
   - **ID**: `registry_creds`
   - **Description**: Docker Hub credentials

### Credential 2: EC2 SSH Credentials

1. **Add Credentials** → Add Credentials

2. **Configure**:
   - **Kind**: SSH Username with private key
   - **Scope**: Global
   - **ID**: `ec2_ssh`
   - **Description**: EC2 SSH Key
   - **Username**: `ec2-user`
   - **Private Key**: Enter directly
     - Paste contents of your `.pem` file
     ```bash
     cat your-key.pem
     ```

### Credential 3: GitHub Credentials (Optional)

Only needed for private repositories.

1. **Add Credentials** → Add Credentials

2. **Configure**:
   - **Kind**: Username with password
   - **Scope**: Global
   - **Username**: Your GitHub username
   - **Password**: GitHub personal access token
   - **ID**: `git_credentials`
   - **Description**: GitHub credentials

---

## Pipeline Configuration

### Step 1: Update Jenkinsfile

Before creating the pipeline, update these variables in `Jenkinsfile`:

```groovy
// Line 6-7: Update with your Docker Hub username
DOCKER_IMAGE_NAME = 'YOUR-DOCKERHUB-USERNAME/cicd-pipeline-app'

// Line 11: Update with your EC2 public IP
EC2_HOST = 'YOUR-EC2-PUBLIC-IP'
```

### Step 2: Commit and Push

```bash
git add Jenkinsfile
git commit -m "Update Jenkinsfile with credentials"
git push origin main
```

### Step 3: Create Jenkins Pipeline Job

1. **New Item**

   - Name: `Complete-CICD-Pipeline`
   - Type: **Pipeline**
   - Click OK

2. **Configure Pipeline**

   **General**:

   - ✅ GitHub project: `https://github.com/valensniyonkuru/Project_Complete_CI_CD_Pipeline_Jenkins-.git`

   **Build Triggers** (optional):

   - ✅ Poll SCM: `H/5 * * * *` (every 5 minutes)
   - OR configure GitHub webhook for instant builds

   **Pipeline**:

   - **Definition**: Pipeline script from SCM
   - **SCM**: Git
   - **Repository URL**: `https://github.com/valensniyonkuru/Project_Complete_CI_CD_Pipeline_Jenkins-.git`
   - **Credentials**: (select git_credentials if private repo)
   - **Branch**: `*/main`
   - **Script Path**: `Jenkinsfile`

3. **Save**

---

## Running the Pipeline

### First Pipeline Run

1. **Trigger Build**

   - Click **Build Now**

2. **Monitor Progress**

   - Click on build number (#1)
   - Click **Console Output**
   - Watch stages execute

3. **Expected Stages**:

   ```
   ✅ Checkout
   ✅ Install Dependencies
   ✅ Run Unit Tests
   ✅ Build Docker Image
   ✅ Push to Registry
   ✅ Deploy to EC2
   ✅ Cleanup
   ✅ Verify Deployment
   ```

4. **Pipeline Duration**: ~3-5 minutes (first run may take longer)

### Monitoring

**Blue Ocean View** (optional):

- Better visualization
- Navigate to: Open Blue Ocean
- View pipeline stages graphically

**Console Output**:

- Real-time logs
- Error messages
- Deployment status

---

## Verification Steps

### 1. Verify Pipeline Success

✅ All stages should show **green checkmarks**

### 2. Verify Application Accessibility

```bash
# From your local machine
curl http://<EC2-PUBLIC-IP>:3000/health
```

Expected response:

```json
{
  "status": "healthy",
  "uptime": 123.456,
  "timestamp": "2026-01-14T17:00:00.000Z"
}
```

### 3. Test API Endpoints

```bash
# Welcome endpoint
curl http://<EC2-PUBLIC-IP>:3000/

# Hello endpoint
curl http://<EC2-PUBLIC-IP>:3000/api/hello?name=DevOps

# Info endpoint
curl http://<EC2-PUBLIC-IP>:3000/api/info
```

### 4. Verify Docker Containers

```bash
# SSH to EC2
ssh -i your-key.pem ec2-user@<EC2-PUBLIC-IP>

# Check running containers
docker ps

# Check container logs
docker logs cicd-app

# Verify health
docker inspect cicd-app | grep -A 5 Health
```

### 5. Verify Cleanup

```bash
# Should only see current image and maybe latest
docker images | grep cicd-pipeline-app

# Should only see one running container
docker ps | grep cicd-app
```

### 6. Browser Test

Open in browser:

```
http://<EC2-PUBLIC-IP>:3000
```

You should see JSON response with welcome message.

---

## Troubleshooting

### Issue 1: Pipeline Fails at Checkout

**Symptoms**: Cannot clone repository

**Solutions**:

```bash
# Check Jenkins has Git installed
git --version

# For private repos, verify git_credentials in Jenkins
# Check repository URL is correct
```

### Issue 2: Pipeline Fails at Tests

**Symptoms**: `npm test` fails

**Solutions**:

```bash
# Run tests locally first
npm install
npm test

# Check Node.js version
node --version  # Should be 18+

# Review test output in console log
```

### Issue 3: Docker Build Fails

**Symptoms**: Cannot build image

**Solutions**:

```bash
# Verify Docker is running on Jenkins
sudo systemctl status docker

# Check jenkins user in docker group
groups jenkins

# Test local Docker build
docker build -t test .
```

### Issue 4: Cannot Push to Docker Hub

**Symptoms**: Unauthorized or forbidden

**Solutions**:

1. Verify Docker Hub credentials in Jenkins
2. Check Docker Hub username in Jenkinsfile
3. Try manual login:
   ```bash
   docker login
   ```

### Issue 5: SSH to EC2 Fails

**Symptoms**: Permission denied or connection refused

**Solutions**:

```bash
# Verify ec2_ssh credentials in Jenkins
# Ensure private key is correct
# Check EC2 security group allows port 22 from Jenkins

# Test manual SSH
ssh -i your-key.pem ec2-user@<EC2-IP>
```

### Issue 6: Deployment Fails

**Symptoms**: Container won't start on EC2

**Solutions**:

```bash
# SSH to EC2 and check
docker ps -a
docker logs cicd-app

# Check if port 3000 is available
sudo netstat -tlnp | grep 3000

# Manually run container
docker run -p 3000:3000 your-image:latest
```

### Issue 7: Application Not Accessible

**Symptoms**: Cannot access app on port 3000

**Solutions**:

1. Check EC2 security group allows port 3000
2. Verify container is running:
   ```bash
   docker ps
   ```
3. Check application logs:
   ```bash
   docker logs cicd-app
   ```
4. Test from EC2 itself:
   ```bash
   curl localhost:3000/health
   ```

### Issue 8: Health Check Fails

**Symptoms**: Health check returns error

**Solutions**:

```bash
# Check container is running
docker ps

# Check application logs
docker logs cicd-app

# Test health endpoint manually
curl localhost:3000/health

# Verify Node.js app started correctly
docker exec cicd-app ps aux
```

---

## Maintenance

### Regular Tasks

**Daily**:

- Monitor Jenkins build status
- Check application accessibility

**Weekly**:

- Review Jenkins logs
- Check disk space on EC2
- Review Docker image sizes

**Monthly**:

- Update Jenkins plugins
- Update base Docker images
- Review and rotate credentials
- Update dependencies (npm audit)

### Cleanup Commands

```bash
# Remove old Docker images (on EC2)
docker image prune -a -f

# Remove stopped containers
docker container prune -f

# Check disk usage
df -h
docker system df

# Clean Jenkins workspace
# Jenkins → Manage Jenkins → Prepare for Shutdown
# Then cleanup old builds
```

### Updating the Application

1. **Make code changes**
2. **Commit and push**:
   ```bash
   git add .
   git commit -m "Update feature X"
   git push origin main
   ```
3. **Jenkins auto-builds** (if webhook/polling configured)
4. **OR manually trigger**: Build Now

### Scaling Considerations

**For Production**:

- Use separate Jenkins server
- Implement AWS Auto Scaling
- Use Application Load Balancer
- Set up monitoring (CloudWatch)
- Implement log aggregation
- Use AWS ECR instead of Docker Hub
- Implement secrets management (AWS Secrets Manager)

---

## Screenshots & Evidence

### Required Screenshots

1. **Jenkins Pipeline Success**

   - Full pipeline with green checkmarks
   - Save to: `screenshots/01-jenkins-pipeline-success.png`

2. **Build Logs**

   - Console output showing all stages
   - Save to: `screenshots/02-build-logs.png`

3. **Application Accessibility**

   - Browser showing application response
   - Save to: `screenshots/03-app-browser.png`

4. **Health Check**

   - Terminal showing curl health check
   - Save to: `screenshots/04-health-check.png`

5. **Docker Containers**
   - `docker ps` output on EC2
   - Save to: `screenshots/05-docker-containers.png`

### Capturing Screenshots

**Jenkins**:

- Use browser screenshot tool
- Ensure full pipeline is visible

**Terminal Commands**:

```bash
# Linux/Mac
script -c "your command" typescript
# Screenshot the output

# Windows WSL
# Use Windows Snipping Tool
```

---

## Support & Resources

### Documentation

- [Jenkins Documentation](https://www.jenkins.io/doc/)
- [Docker Documentation](https://docs.docker.com/)
- [Express.js Guide](https://expressjs.com/)
- [AWS EC2 Guide](https://docs.aws.amazon.com/ec2/)

### Common Commands Reference

```bash
# Jenkins
sudo systemctl status jenkins
sudo systemctl restart jenkins
sudo cat /var/lib/jenkins/secrets/initialAdminPassword

# Docker
docker ps
docker logs <container>
docker images
docker system prune -a

# Application
curl http://localhost:3000/health
npm test
npm start

# EC2
ssh -i key.pem ec2-user@<IP>
df -h
top
```

---

## Contact

For issues or questions:

- Check troubleshooting section
- Review Jenkins console logs
- Check container logs
- Review GitHub repository issues

---

**Last Updated**: 2026-01-14

**Version**: 1.0.0
