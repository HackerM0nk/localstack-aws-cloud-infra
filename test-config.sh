#!/bin/bash

echo "🧪 Testing LocalStack AWS Infrastructure Configuration"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Test Docker Compose file
echo -e "${YELLOW}Testing Docker Compose configuration...${NC}"
if docker-compose config > /dev/null 2>&1; then
    echo -e "${GREEN}✓ Docker Compose file is valid${NC}"
else
    echo -e "${RED}✗ Docker Compose file has errors${NC}"
    docker-compose config
    exit 1
fi

# Test Terraform configuration
echo -e "${YELLOW}Testing Terraform configuration...${NC}"
cd terraform
terraform init -backend=false > /dev/null 2>&1
if terraform validate > /dev/null 2>&1; then
    echo -e "${GREEN}✓ Terraform configuration is valid${NC}"
else
    echo -e "${RED}✗ Terraform configuration has errors${NC}"
    terraform validate
    exit 1
fi
cd ..

# Check script permissions
echo -e "${YELLOW}Checking script permissions...${NC}"
for script in scripts/*.sh; do
    if [ -x "$script" ]; then
        echo -e "${GREEN}✓ $script is executable${NC}"
    else
        echo -e "${RED}✗ $script is not executable${NC}"
        chmod +x "$script"
        echo -e "${YELLOW}  Fixed permissions for $script${NC}"
    fi
done

echo ""
echo -e "${GREEN}🎉 Configuration test completed successfully!${NC}"
echo ""
echo "All configuration files are valid and ready for deployment."
echo ""
echo "To proceed with deployment:"
echo "1. Ensure Docker is running"
echo "2. Run: docker-compose up -d"
echo "3. Run: cd terraform && terraform init && terraform plan"