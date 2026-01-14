# Complete CI/CD Pipeline with Jenkins

![CI/CD Pipeline](https://img.shields.io/badge/CI%2FCD-Jenkins-red)
![Docker](https://img.shields.io/badge/Docker-Enabled-blue)
![Node.js](https://img.shields.io/badge/Node.js-18-green)
![AWS](https://img.shields.io/badge/AWS-EC2-orange)

A complete end-to-end CI/CD pipeline using Jenkins that builds, tests, containerizes, and deploys a Node.js/Express web application to AWS EC2.

## 🎯 Project Overview

This project demonstrates a production-ready CI/CD pipeline with:

- **Node.js/Express** web application with REST API
- **Automated testing** with Jest and Supertest
- **Docker containerization** with multi-stage builds
- **Jenkins pipeline** for continuous integration and deployment
- **AWS EC2 deployment** in Frankfurt (eu-central-1)
- **Automated cleanup** of old containers and images

## 🏗️ Architecture

```
┌─────────────┐     ┌──────────────┐     ┌─────────────┐
│   GitHub    │────▶│   Jenkins    │────▶│  Docker Hub │
│  Repository │     │   Pipeline   │     │   Registry  │
└─────────────┘     └──────────────┘     └─────────────┘
                            │                      │
                            │                      │
                            ▼                      │
                    ┌──────────────┐               │
                    │   EC2 Host   │◀──────────────┘
                    │  (Frankfurt) │
                    └──────────────┘
                            │
                            ▼
                    ┌──────────────┐
                    │ Application  │
                    │   Running    │
                    └──────────────┘
```

## 🚀 Features

### Application

- ✅ RESTful API with Express.js
- ✅ Health check endpoint
- ✅ Comprehensive unit tests (100% coverage goal)
- ✅ Request logging middleware
- ✅ Error handling

### CI/CD Pipeline

- ✅ Automated source checkout
- ✅ Dependency installation
- ✅ Unit test execution
- ✅ Docker image building
- ✅ Registry push (Docker Hub)
- ✅ Automated EC2 deployment
- ✅ Health check verification
- ✅ Cleanup old resources

### DevOps

- ✅ Multi-stage Dockerfile for optimization
- ✅ Non-root container user (security)
- ✅ Container health checks
- ✅ Automated deployment scripts
- ✅ Infrastructure as Code

## 📁 Project Structure

```
Project_Complete_CI_CD_Pipeline_Jenkins/
├── app.js                 # Express application
├── app.test.js           # Jest unit tests
├── package.json          # Node.js dependencies
├── Dockerfile            # Container image definition
├── .dockerignore         # Docker build exclusions
├── Jenkinsfile           # CI/CD pipeline definition
├── .gitignore            # Git exclusions
├── .env.example          # Environment template
├── README.md             # This file
├── RUNBOOK.md            # Operational guide
├── scripts/
│   ├── setup-ec2.sh      # EC2 instance setup
│   └── deploy.sh         # Deployment script
└── screenshots/          # Pipeline evidence
```

## 🛠️ Technology Stack

| Component            | Technology                     |
| -------------------- | ------------------------------ |
| **Application**      | Node.js 18, Express.js 4       |
| **Testing**          | Jest, Supertest                |
| **Containerization** | Docker, Multi-stage builds     |
| **CI/CD**            | Jenkins (Declarative Pipeline) |
| **Cloud**            | AWS EC2 (Amazon Linux 2)       |
| **Registry**         | Docker Hub                     |
| **Region**           | eu-central-1 (Frankfurt)       |
| **Version Control**  | Git, GitHub                    |

## 📋 Prerequisites

Before you begin, ensure you have:

- ✅ AWS Account with EC2 access
- ✅ GitHub account and repository
- ✅ Docker Hub account
- ✅ EC2 instance in eu-central-1
- ✅ Security group configured (ports 22, 3000, 8080)
- ✅ SSH key pair for EC2 access

## 🚀 Quick Start

### 1. Clone Repository

```bash
git clone https://github.com/valensniyonkuru/Project_Complete_CI_CD_Pipeline_Jenkins-.git
cd Project_Complete_CI_CD_Pipeline_Jenkins
```

### 2. Local Development

```bash
# Install dependencies
npm install

# Run tests
npm test

# Start application
npm start

# Access application
curl http://localhost:3000/health
```

### 3. Setup EC2 Instance

```bash
# SSH to your EC2 instance
ssh -i your-key.pem ec2-user@your-ec2-ip

# Upload and run setup script
chmod +x scripts/setup-ec2.sh
./scripts/setup-ec2.sh
```

### 4. Configure Jenkins

See [RUNBOOK.md](RUNBOOK.md) for detailed Jenkins setup instructions.

### 5. Run Pipeline

1. Create new Pipeline job in Jenkins
2. Point to your GitHub repository
3. Specify `Jenkinsfile` as pipeline script
4. Configure credentials
5. Build now!

## 🔗 API Endpoints

| Endpoint     | Method | Description             |
| ------------ | ------ | ----------------------- |
| `/`          | GET    | Welcome message         |
| `/health`    | GET    | Health check status     |
| `/api/hello` | GET    | Hello world greeting    |
| `/api/info`  | GET    | Application information |
| `/api/echo`  | POST   | Echo request body       |

### Example Usage

```bash
# Health check
curl http://<EC2-IP>:3000/health

# Get info
curl http://<EC2-IP>:3000/api/info

# Personalized greeting
curl http://<EC2-IP>:3000/api/hello?name=Jenkins

# Echo endpoint
curl -X POST http://<EC2-IP>:3000/api/echo \
  -H "Content-Type: application/json" \
  -d '{"message":"Hello CI/CD"}'
```

## 📊 Pipeline Stages

1. **Checkout** - Clone source code from GitHub
2. **Install Dependencies** - Run `npm ci` for clean install
3. **Run Unit Tests** - Execute Jest test suite
4. **Build Docker Image** - Create optimized container
5. **Push to Registry** - Upload to Docker Hub
6. **Deploy to EC2** - SSH and deploy container
7. **Cleanup** - Remove old images and containers
8. **Verify Deployment** - Health check validation

## 🔒 Security Considerations

- ✅ Non-root container user
- ✅ Multi-stage builds (minimal attack surface)
- ✅ Secrets stored in Jenkins credentials
- ✅ SSH key authentication
- ✅ Security group restrictions
- ✅ Regular image cleanup

## 📸 Evidence & Screenshots

All pipeline execution screenshots and logs are stored in the `screenshots/` directory:

- Jenkins pipeline successful run
- Application accessibility verification
- Docker deployment confirmation
- Health check responses

## 📚 Documentation

- **[RUNBOOK.md](RUNBOOK.md)** - Complete operational guide
- **[Jenkinsfile](Jenkinsfile)** - Pipeline configuration
- **[Dockerfile](Dockerfile)** - Container build instructions

## 🧪 Testing

```bash
# Run all tests
npm test

# Run with coverage
npm test -- --coverage

# Run in watch mode
npm test -- --watch
```

## 🐳 Docker Commands

```bash
# Build image locally
docker build -t cicd-app:local .

# Run container locally
docker run -p 3000:3000 cicd-app:local

# Check health
docker ps
docker logs cicd-app
```

## 🔧 Troubleshooting

See [RUNBOOK.md](RUNBOOK.md) for detailed troubleshooting guide.

## 📝 License

MIT License - feel free to use this project for learning and development.

## 👤 Author

**Valens Niyonkuru**

- GitHub: [@valensniyonkuru](https://github.com/valensniyonkuru)
- Repository: [Project_Complete_CI_CD_Pipeline_Jenkins-](https://github.com/valensniyonkuru/Project_Complete_CI_CD_Pipeline_Jenkins-.git)

## 🙏 Acknowledgments

- Jenkins Community for excellent CI/CD tools
- Docker for containerization platform
- AWS for cloud infrastructure
- Express.js team for the web framework

---

**Built with ❤️ for DevOps excellence**
