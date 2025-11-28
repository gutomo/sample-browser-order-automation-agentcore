# Development Container for AWS Deployment

This devcontainer provides a complete development environment for the Browser Order Automation application with all necessary tools for AWS deployment.

## Features

### Pre-installed Tools

- **Python 3.11** - Backend runtime
- **Node.js 18** - Frontend development
- **AWS CLI v2** - AWS service management
- **Terraform 1.9.8** - Infrastructure as Code
- **AWS CDK** - Cloud Development Kit
- **AWS SAM CLI** - Serverless Application Model
- **Docker CLI** - Container building and management
- **PostgreSQL 15** - Local database for development
- **Playwright** - Browser automation testing

### VS Code Extensions

The following extensions are automatically installed:

- Python development (Python, Pylance, Black formatter)
- JavaScript/TypeScript (ESLint, Prettier)
- AWS Toolkit
- Terraform
- Docker
- GitLens
- YAML, TOML support

### Services

- **PostgreSQL Database** - Running on port 5432
  - Database: `order_automation`
  - User: `postgres`
  - Password: `postgres`

- **Port Forwarding**:
  - 8000 - Backend API
  - 3000 - Frontend Dev Server
  - 5432 - PostgreSQL

## Getting Started

### Prerequisites

1. **Docker Desktop** - Install from [docker.com](https://www.docker.com/products/docker-desktop)
2. **VS Code** - Install from [code.visualstudio.com](https://code.visualstudio.com/)
3. **Remote Containers Extension** - Install from VS Code marketplace

### AWS Credentials

The devcontainer automatically mounts your local AWS credentials from `~/.aws` directory. Make sure you have configured AWS CLI on your host machine:

```bash
aws configure
```

Or set up AWS credentials using environment variables or AWS SSO.

### Opening the Project

1. Open the project folder in VS Code
2. When prompted, click "Reopen in Container"
   - Or use Command Palette (F1) → "Dev Containers: Reopen in Container"
3. Wait for the container to build and start (first time takes 5-10 minutes)
4. The `post-create.sh` script will automatically:
   - Install Python dependencies
   - Install Node.js dependencies
   - Set up database
   - Create `.env` files from examples

## Usage

### Backend Development

```bash
# Navigate to backend
cd backend

# Activate virtual environment (if not already active)
source ~/.venv/bin/activate

# Run the development server
python app.py

# Run tests
pytest tests/

# Format code
black .
isort .
```

### Frontend Development

```bash
# Navigate to frontend
cd frontend

# Start development server
npm start

# Run tests
npm test

# Build for production
npm run build
```

### AWS Deployment

```bash
# Navigate to terraform directory
cd terraform

# Copy and configure variables
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your settings

# Initialize Terraform
terraform init

# Plan deployment
terraform plan

# Apply infrastructure
terraform apply

# Destroy infrastructure (when needed)
terraform destroy
```

### Database Management

```bash
# Connect to PostgreSQL
psql -h localhost -U postgres -d order_automation

# Run migrations
cd backend
alembic upgrade head

# Create new migration
alembic revision --autogenerate -m "Description"

# Rollback migration
alembic downgrade -1
```

### Docker Operations

Build the application Docker image:

```bash
# Build from project root
docker build -t order-automation:dev .

# Test the image locally
docker run -p 8080:8080 \
  -e AWS_REGION=us-west-2 \
  order-automation:dev
```

## Environment Variables

### Backend (.env)

Create `backend/.env` based on `.env.example`:

```bash
AWS_REGION=us-west-2
FLASK_ENV=development
DATABASE_URL=postgresql://postgres:postgres@localhost:5432/order_automation
ALLOWED_ORIGINS=http://localhost:3000
ADMIN_PASSWORD=your-password-here
```

### Frontend (.env)

Create `frontend/.env`:

```bash
REACT_APP_API_URL=http://localhost:8000
```

## Troubleshooting

### Container won't start

1. Ensure Docker Desktop is running
2. Check Docker has enough resources (4GB+ RAM recommended)
3. Try rebuilding: Command Palette → "Dev Containers: Rebuild Container"

### Database connection issues

```bash
# Check if PostgreSQL is running
docker-compose ps

# View database logs
docker-compose logs db

# Restart database service
docker-compose restart db
```

### AWS CLI not authenticated

```bash
# Verify credentials are mounted
ls -la ~/.aws

# Test AWS access
aws sts get-caller-identity

# Configure AWS if needed (will update host machine)
aws configure
```

### Python dependencies not installed

```bash
# Manually run post-create script
bash .devcontainer/post-create.sh

# Or install directly
cd backend
source ~/.venv/bin/activate
pip install -r requirements.txt
```

## Customization

### Modifying the Container

Edit `.devcontainer/Dockerfile` to add additional tools or dependencies, then rebuild the container.

### Adding VS Code Extensions

Add extension IDs to the `extensions` array in `.devcontainer/devcontainer.json`.

### Changing Environment Variables

Update `remoteEnv` in `.devcontainer/devcontainer.json` or modify `.env` files.

## Best Practices

1. **Git Configuration** - Configure git user in the container:
   ```bash
   git config --global user.name "Your Name"
   git config --global user.email "your.email@example.com"
   ```

2. **AWS Credentials** - Never commit AWS credentials to git. Always use environment variables or AWS credentials file.

3. **Database Backups** - The PostgreSQL data is persisted in a Docker volume. To backup:
   ```bash
   docker-compose exec db pg_dump -U postgres order_automation > backup.sql
   ```

4. **Resource Management** - Stop the container when not in use to free resources:
   - Close VS Code window or
   - Command Palette → "Dev Containers: Close Remote Connection"

## Additional Resources

- [VS Code Dev Containers Documentation](https://code.visualstudio.com/docs/devcontainers/containers)
- [AWS CLI Documentation](https://docs.aws.amazon.com/cli/)
- [Terraform Documentation](https://www.terraform.io/docs)
- [Project README](../README.md)
