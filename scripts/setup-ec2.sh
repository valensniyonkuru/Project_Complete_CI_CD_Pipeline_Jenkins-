#!/bin/bash
# EC2 Setup Script for Jenkins CI/CD Pipeline
# Run this script on your EC2 instance (Amazon Linux 2)

set -e

echo "================================"
echo "EC2 Instance Setup for CI/CD"
echo "================================"

# Update system
echo "Updating system packages..."
sudo yum update -y

# Install Docker
echo "Installing Docker..."
sudo yum install -y docker
sudo systemctl start docker
sudo systemctl enable docker
sudo usermod -aG docker ec2-user

# Install Docker Compose (optional but useful)
echo "Installing Docker Compose..."
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

# Install Git
echo "Installing Git..."
sudo yum install -y git

# Install Node.js (for local testing if needed)
echo "Installing Node.js..."
curl -sL https://rpm.nodesource.com/setup_18.x | sudo bash -
sudo yum install -y nodejs

# Install jq for JSON parsing
echo "Installing jq..."
sudo yum install -y jq

# Install Java for Jenkins
echo "Installing Java 11..."
sudo yum install -y java-11-openjdk java-11-openjdk-devel

# Install Jenkins
echo "Installing Jenkins..."
sudo wget -O /etc/yum.repos.d/jenkins.repo https://pkg.jenkins.io/redhat-stable/jenkins.repo
sudo rpm --import https://pkg.jenkins.io/redhat-stable/jenkins.io-2023.key
sudo yum install -y jenkins

# Start Jenkins
echo "Starting Jenkins..."
sudo systemctl start jenkins
sudo systemctl enable jenkins

# Add jenkins user to docker group
sudo usermod -aG docker jenkins

# Restart Docker to apply group changes
sudo systemctl restart docker

# Wait for Jenkins to start
echo "Waiting for Jenkins to start..."
sleep 30

# Get Jenkins initial admin password
echo "================================"
echo "Jenkins Initial Setup"
echo "================================"
if [ -f /var/lib/jenkins/secrets/initialAdminPassword ]; then
    echo "Jenkins initial admin password:"
    sudo cat /var/lib/jenkins/secrets/initialAdminPassword
    echo ""
fi

# Display versions
echo "================================"
echo "Installed Versions"
echo "================================"
docker --version
docker-compose --version
git --version
node --version
npm --version
java --version
echo ""

# Display network information
echo "================================"
echo "Network Information"
echo "================================"
echo "Private IP: $(hostname -I | awk '{print $1}')"
echo "Public IP: (check AWS Console or run: curl ifconfig.me)"
echo ""

# Security group reminder
echo "================================"
echo "IMPORTANT: Security Group Setup"
echo "================================"
echo "Make sure your EC2 security group allows:"
echo "  - Port 22 (SSH)"
echo "  - Port 80 (HTTP) - optional"
echo "  - Port 3000 (Application)"
echo "  - Port 8080 (Jenkins UI)"
echo ""

# Jenkins URL
echo "================================"
echo "Access Jenkins"
echo "================================"
echo "Jenkins will be available at:"
echo "http://<YOUR-EC2-PUBLIC-IP>:8080"
echo ""
echo "Please logout and login again for group changes to take effect:"
echo "Run: logout"
echo ""

echo "✅ Setup completed successfully!"
