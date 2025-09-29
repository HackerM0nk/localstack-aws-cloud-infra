#!/bin/bash

set -e

echo "🚀 Setting up LocalStack AWS Infrastructure Prototype"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if Docker is installed and running
check_docker() {
    echo -e "${YELLOW}Checking Docker...${NC}"
    if ! command -v docker &> /dev/null; then
        echo -e "${RED}Docker is not installed. Please install Docker first.${NC}"
        exit 1
    fi

    if ! docker info &> /dev/null; then
        echo -e "${RED}Docker is not running. Please start Docker first.${NC}"
        exit 1
    fi
    echo -e "${GREEN}✓ Docker is installed and running${NC}"
}

# Check if Terraform is installed
check_terraform() {
    echo -e "${YELLOW}Checking Terraform...${NC}"
    if ! command -v terraform &> /dev/null; then
        echo -e "${RED}Terraform is not installed. Please install Terraform first.${NC}"
        echo "Visit: https://developer.hashicorp.com/terraform/downloads"
        exit 1
    fi
    echo -e "${GREEN}✓ Terraform is installed${NC}"
}

# Start LocalStack container
start_localstack() {
    echo -e "${YELLOW}Starting LocalStack container...${NC}"
    docker-compose up -d

    echo -e "${YELLOW}Waiting for LocalStack to be ready...${NC}"
    timeout=60
    while [ $timeout -gt 0 ]; do
        if curl -s http://localhost:4566/_localstack/health > /dev/null 2>&1; then
            echo -e "${GREEN}✓ LocalStack is ready${NC}"
            return 0
        fi
        echo "Waiting for LocalStack... ($timeout seconds left)"
        sleep 5
        timeout=$((timeout - 5))
    done

    echo -e "${RED}✗ LocalStack failed to start within 60 seconds${NC}"
    exit 1
}

# Initialize Terraform
init_terraform() {
    echo -e "${YELLOW}Initializing Terraform...${NC}"
    cd terraform
    terraform init
    echo -e "${GREEN}✓ Terraform initialized${NC}"
    cd ..
}

# Main execution
main() {
    echo "========================================="
    echo "LocalStack AWS Infrastructure Setup"
    echo "========================================="

    check_docker
    check_terraform
    start_localstack
    init_terraform

    echo ""
    echo -e "${GREEN}🎉 Setup completed successfully!${NC}"
    echo ""
    echo "Next steps:"
    echo "1. Run './scripts/deploy.sh' to deploy the infrastructure"
    echo "2. Run './scripts/cleanup.sh' to clean up resources"
    echo ""
    echo "LocalStack Dashboard: http://localhost:4566"
}

main "$@"