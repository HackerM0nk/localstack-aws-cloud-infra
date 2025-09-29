#!/bin/bash

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}🏗️  Deploying AWS Infrastructure to LocalStack${NC}"

# Check if LocalStack is running
check_localstack() {
    echo -e "${YELLOW}Checking LocalStack status...${NC}"
    if ! curl -s http://localhost:4566/_localstack/health > /dev/null 2>&1; then
        echo -e "${RED}✗ LocalStack is not running. Please run './scripts/setup.sh' first.${NC}"
        exit 1
    fi
    echo -e "${GREEN}✓ LocalStack is running${NC}"
}

# Plan Terraform deployment
terraform_plan() {
    echo -e "${YELLOW}Planning Terraform deployment...${NC}"
    cd terraform
    terraform plan -out=tfplan
    cd ..
    echo -e "${GREEN}✓ Terraform plan completed${NC}"
}

# Apply Terraform configuration
terraform_apply() {
    echo -e "${YELLOW}Applying Terraform configuration...${NC}"
    cd terraform
    terraform apply tfplan
    cd ..
    echo -e "${GREEN}✓ Infrastructure deployed successfully${NC}"
}

# Show infrastructure details
show_outputs() {
    echo -e "${YELLOW}Infrastructure Details:${NC}"
    cd terraform
    echo -e "${BLUE}================================================${NC}"
    terraform output
    echo -e "${BLUE}================================================${NC}"
    cd ..
}

# Verify EKS cluster
verify_cluster() {
    echo -e "${YELLOW}Verifying EKS cluster...${NC}"
    cd terraform

    CLUSTER_NAME=$(terraform output -raw cluster_id 2>/dev/null || echo "localstack-eks")
    ENDPOINT=$(terraform output -raw cluster_endpoint 2>/dev/null || echo "Not available")

    echo -e "${BLUE}Cluster Name: ${NC}$CLUSTER_NAME"
    echo -e "${BLUE}Cluster Endpoint: ${NC}$ENDPOINT"

    cd ..
}

# Deploy nginx application to EKS
deploy_nginx_to_eks() {
    echo -e "${YELLOW}Deploying nginx application to EKS cluster...${NC}"

    # Check if kubectl configuration script exists
    if [ -f "scripts/configure-kubectl.sh" ]; then
        echo "Running kubectl configuration and nginx deployment..."
        ./scripts/configure-kubectl.sh
    else
        echo -e "${YELLOW}kubectl configuration script not found, skipping nginx deployment${NC}"
    fi
}

# Main execution
main() {
    echo "========================================="
    echo "LocalStack AWS Infrastructure Deployment"
    echo "========================================="

    check_localstack
    terraform_plan
    terraform_apply
    show_outputs
    verify_cluster
    deploy_nginx_to_eks

    echo ""
    echo -e "${GREEN}🎉 Deployment completed successfully!${NC}"
    echo ""
    echo "Your AWS infrastructure is now running in LocalStack:"
    echo "• VPC with public and private subnets"
    echo "• Internet Gateway and NAT Gateways"
    echo "• EKS cluster with worker nodes"
    echo "• Security groups and IAM roles"
    echo "• Nginx application deployed in EKS"
    echo ""
    echo "To interact with the cluster:"
    echo "export KUBECONFIG=~/.kube/config-localstack"
    echo "kubectl get pods -n demo"
    echo ""
    echo "To access nginx:"
    echo "kubectl port-forward -n demo service/nginx-service 8080:80"
    echo ""
    echo "To clean up: './scripts/cleanup.sh'"
}

main "$@"