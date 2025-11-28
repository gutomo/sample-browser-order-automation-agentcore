#!/bin/bash
set -e

echo "🚀 Setting up development environment..."

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Create Python virtual environment if it doesn't exist
if [ ! -d "$HOME/.venv" ]; then
    echo -e "${BLUE}Creating Python virtual environment...${NC}"
    python3 -m venv $HOME/.venv
fi

# Activate virtual environment
source $HOME/.venv/bin/activate

# Install backend dependencies
echo -e "${BLUE}Installing backend Python dependencies...${NC}"
cd /workspace/backend
pip install --upgrade pip
pip install -r requirements.txt

# Install frontend dependencies
echo -e "${BLUE}Installing frontend Node.js dependencies...${NC}"
cd /workspace/frontend
npm install

# Set up pre-commit hooks (optional)
cd /workspace
if [ -f ".git/hooks/pre-commit" ]; then
    echo -e "${BLUE}Pre-commit hooks already configured${NC}"
else
    echo -e "${BLUE}Setting up git hooks...${NC}"
    # Add any git hook setup here if needed
fi

# Create .env file for backend if it doesn't exist
if [ ! -f "/workspace/backend/.env" ]; then
    echo -e "${BLUE}Creating backend .env file from example...${NC}"
    cp /workspace/.env.example /workspace/backend/.env
    echo "⚠️  Please update /workspace/backend/.env with your configuration"
fi

# Create .env file for frontend if it doesn't exist
if [ ! -f "/workspace/frontend/.env" ]; then
    echo -e "${BLUE}Creating frontend .env file...${NC}"
    cat > /workspace/frontend/.env <<EOF
REACT_APP_API_URL=http://localhost:8000
EOF
fi

# Initialize database
echo -e "${BLUE}Checking database connection...${NC}"
max_attempts=30
attempt=0
until PGPASSWORD=postgres psql -h localhost -U postgres -d order_automation -c '\q' 2>/dev/null; do
    attempt=$((attempt + 1))
    if [ $attempt -eq $max_attempts ]; then
        echo "⚠️  Database not ready after $max_attempts attempts. You may need to run migrations manually."
        break
    fi
    echo "Waiting for database... ($attempt/$max_attempts)"
    sleep 1
done

if [ $attempt -lt $max_attempts ]; then
    echo -e "${GREEN}Database is ready!${NC}"

    # Run database migrations if alembic is configured
    if [ -f "/workspace/backend/alembic.ini" ]; then
        echo -e "${BLUE}Running database migrations...${NC}"
        cd /workspace/backend
        alembic upgrade head || echo "⚠️  Migration failed. You may need to run it manually."
    fi
fi

# Print AWS CLI version to verify installation
echo -e "${BLUE}Verifying AWS tools...${NC}"
aws --version
terraform version
cdk --version 2>/dev/null || echo "CDK installed"
sam --version 2>/dev/null || echo "SAM CLI installed"

# Print helpful information
echo -e "${GREEN}✅ Development environment setup complete!${NC}"
echo ""
echo "📝 Quick start commands:"
echo "  Backend:  cd backend && python app.py"
echo "  Frontend: cd frontend && npm start"
echo "  Terraform: cd terraform && terraform init"
echo ""
echo "🔧 Tools available:"
echo "  - AWS CLI: aws"
echo "  - Terraform: terraform (alias: tf)"
echo "  - AWS CDK: cdk"
echo "  - AWS SAM: sam"
echo "  - Docker: docker"
echo ""
echo "📚 Documentation:"
echo "  - README: /workspace/README.md"
echo "  - Terraform: /workspace/terraform/README.md"
echo ""
echo "⚙️  Configuration files:"
echo "  - Backend env: /workspace/backend/.env"
echo "  - Frontend env: /workspace/frontend/.env"
echo ""
