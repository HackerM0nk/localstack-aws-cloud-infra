#!/bin/bash

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

CLUSTER_NAME=${1:-"localstack-eks"}
REGION=${2:-"us-east-1"}

echo -e "${BLUE}🔧 Configuring kubectl for LocalStack EKS${NC}"

# Check if AWS CLI is available
check_aws_cli() {
    echo -e "${YELLOW}Checking AWS CLI...${NC}"
    if ! command -v aws &> /dev/null; then
        echo -e "${RED}AWS CLI is not installed. Please install it first.${NC}"
        echo "Visit: https://aws.amazon.com/cli/"
        exit 1
    fi
    echo -e "${GREEN}✓ AWS CLI is available${NC}"
}

# Configure AWS credentials for LocalStack
configure_aws_credentials() {
    echo -e "${YELLOW}Setting AWS credentials for LocalStack...${NC}"

    export AWS_ACCESS_KEY_ID=test
    export AWS_SECRET_ACCESS_KEY=test
    export AWS_SESSION_TOKEN=test
    export AWS_DEFAULT_REGION=$REGION
    export AWS_ENDPOINT_URL=http://localhost:4566

    echo -e "${GREEN}✓ AWS credentials configured${NC}"
}

# Update kubeconfig for LocalStack EKS
update_kubeconfig() {
    echo -e "${YELLOW}Updating kubeconfig for LocalStack EKS cluster...${NC}"

    # Update kubeconfig using AWS CLI with LocalStack endpoint
    aws eks update-kubeconfig \
        --region $REGION \
        --name $CLUSTER_NAME \
        --endpoint-url http://localhost:4566 \
        --kubeconfig ~/.kube/config-localstack

    echo -e "${GREEN}✓ Kubeconfig updated${NC}"
}

# Test kubectl connection
test_kubectl_connection() {
    echo -e "${YELLOW}Testing kubectl connection...${NC}"

    # Set KUBECONFIG to use LocalStack config
    export KUBECONFIG=~/.kube/config-localstack

    # Test cluster connection
    if kubectl cluster-info &> /dev/null; then
        echo -e "${GREEN}✓ Successfully connected to EKS cluster${NC}"
        kubectl cluster-info
    else
        echo -e "${RED}✗ Failed to connect to EKS cluster${NC}"
        echo "Make sure the EKS cluster is running in LocalStack"
        exit 1
    fi
}

# Deploy nginx application
deploy_nginx() {
    echo -e "${YELLOW}Deploying nginx application...${NC}"

    export KUBECONFIG=~/.kube/config-localstack

    # Apply all Kubernetes manifests
    echo "Creating namespace..."
    kubectl apply -f k8s/nginx-namespace.yaml

    echo "Applying configmap..."
    kubectl apply -f k8s/nginx-configmap.yaml

    echo "Deploying nginx application..."
    kubectl apply -f k8s/nginx-deployment.yaml

    echo "Creating service..."
    kubectl apply -f k8s/nginx-service.yaml

    echo -e "${GREEN}✓ Nginx deployment completed${NC}"
}

# Get deployment status
get_deployment_status() {
    echo -e "${YELLOW}Checking deployment status...${NC}"

    export KUBECONFIG=~/.kube/config-localstack

    echo -e "${BLUE}Pods in demo namespace:${NC}"
    kubectl get pods -n demo -o wide

    echo ""
    echo -e "${BLUE}Services in demo namespace:${NC}"
    kubectl get services -n demo

    echo ""
    echo -e "${BLUE}Deployment status:${NC}"
    kubectl get deployments -n demo
}

# Show access instructions
show_access_instructions() {
    echo ""
    echo -e "${GREEN}🎉 Deployment completed successfully!${NC}"
    echo ""
    echo "To interact with the cluster, use:"
    echo -e "${BLUE}export KUBECONFIG=~/.kube/config-localstack${NC}"
    echo ""
    echo "Useful commands:"
    echo "• kubectl get pods -n demo"
    echo "• kubectl get services -n demo"
    echo "• kubectl logs -n demo deployment/nginx-deployment"
    echo "• kubectl describe service nginx-service -n demo"
    echo ""
    echo "To access the nginx application:"
    echo "• kubectl port-forward -n demo service/nginx-service 8080:80"
    echo "• Then visit: http://localhost:8080"
}

# Main execution
main() {
    echo "========================================="
    echo "kubectl Configuration for LocalStack EKS"
    echo "========================================="

    check_aws_cli
    configure_aws_credentials
    update_kubeconfig
    test_kubectl_connection
    deploy_nginx
    get_deployment_status
    show_access_instructions
}

main "$@"