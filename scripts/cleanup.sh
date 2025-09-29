#!/bin/bash

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}🧹 Cleaning up LocalStack AWS Infrastructure${NC}"

# Clean up Kubernetes resources
cleanup_kubernetes() {
    echo -e "${YELLOW}Cleaning up Kubernetes resources...${NC}"

    if [ -f "$HOME/.kube/config-localstack" ]; then
        export KUBECONFIG=~/.kube/config-localstack

        # Try to delete nginx resources
        if command -v kubectl &> /dev/null; then
            echo "Removing nginx deployment..."
            kubectl delete -f k8s/ --ignore-not-found=true 2>/dev/null || true
        fi

        # Remove LocalStack kubeconfig
        rm -f "$HOME/.kube/config-localstack"
        echo -e "${GREEN}✓ Kubernetes resources cleaned${NC}"
    else
        echo -e "${YELLOW}No LocalStack kubeconfig found${NC}"
    fi
}

# Destroy Terraform infrastructure
terraform_destroy() {
    echo -e "${YELLOW}Destroying Terraform infrastructure...${NC}"
    if [ -d "terraform" ] && [ -f "terraform/terraform.tfstate" ]; then
        cd terraform
        terraform destroy -auto-approve
        cd ..
        echo -e "${GREEN}✓ Infrastructure destroyed${NC}"
    else
        echo -e "${YELLOW}No Terraform state found, skipping destroy${NC}"
    fi
}

# Stop LocalStack container
stop_localstack() {
    echo -e "${YELLOW}Stopping LocalStack container...${NC}"
    docker-compose down
    echo -e "${GREEN}✓ LocalStack container stopped${NC}"
}

# Clean up Docker volumes (optional)
clean_volumes() {
    read -p "Do you want to remove LocalStack data volumes? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo -e "${YELLOW}Removing LocalStack volumes...${NC}"
        docker-compose down -v
        echo -e "${GREEN}✓ Volumes removed${NC}"
    fi
}

# Clean up Terraform files
clean_terraform() {
    read -p "Do you want to remove Terraform state and plan files? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo -e "${YELLOW}Cleaning up Terraform files...${NC}"
        cd terraform
        rm -f terraform.tfstate terraform.tfstate.backup tfplan .terraform.lock.hcl
        rm -rf .terraform/
        cd ..
        echo -e "${GREEN}✓ Terraform files cleaned${NC}"
    fi
}

# Main execution
main() {
    echo "========================================="
    echo "LocalStack AWS Infrastructure Cleanup"
    echo "========================================="

    cleanup_kubernetes
    terraform_destroy
    stop_localstack
    clean_volumes
    clean_terraform

    echo ""
    echo -e "${GREEN}🎉 Cleanup completed successfully!${NC}"
    echo ""
    echo "All resources have been cleaned up."
    echo "To redeploy: './scripts/setup.sh' then './scripts/deploy.sh'"
}

main "$@"