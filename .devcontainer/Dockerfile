# Development container for Browser Order Automation with AWS tools
FROM mcr.microsoft.com/devcontainers/python:3.11-bullseye

# Set environment variables
ENV DEBIAN_FRONTEND=noninteractive
ENV PYTHONUNBUFFERED=1
ENV NODE_VERSION=18

# Install system dependencies
RUN apt-get update && apt-get install -y \
    # Build essentials
    build-essential \
    gcc \
    g++ \
    make \
    git \
    curl \
    wget \
    unzip \
    gnupg \
    lsb-release \
    ca-certificates \
    # Database clients
    postgresql-client \
    libpq-dev \
    # Browser dependencies for Playwright
    libnss3 \
    libnspr4 \
    libatk1.0-0 \
    libatk-bridge2.0-0 \
    libcups2 \
    libdrm2 \
    libdbus-1-3 \
    libxkbcommon0 \
    libatspi2.0-0 \
    libxcomposite1 \
    libxdamage1 \
    libxfixes3 \
    libxrandr2 \
    libgbm1 \
    libpango-1.0-0 \
    libcairo2 \
    libasound2 \
    libwayland-client0 \
    # Image processing
    libjpeg-dev \
    libpng-dev \
    # Utilities
    vim \
    nano \
    jq \
    htop \
    tree \
    less \
    && rm -rf /var/lib/apt/lists/*

# Install Node.js 18
RUN curl -fsSL https://deb.nodesource.com/setup_${NODE_VERSION}.x | bash - \
    && apt-get install -y nodejs \
    && npm install -g npm@latest \
    && node --version && npm --version

# Install AWS CLI v2
RUN curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip" \
    && unzip awscliv2.zip \
    && ./aws/install \
    && rm -rf awscliv2.zip aws \
    && aws --version

# Install Terraform
ARG TERRAFORM_VERSION=1.9.8
RUN wget https://releases.hashicorp.com/terraform/${TERRAFORM_VERSION}/terraform_${TERRAFORM_VERSION}_linux_amd64.zip \
    && unzip terraform_${TERRAFORM_VERSION}_linux_amd64.zip \
    && mv terraform /usr/local/bin/ \
    && rm terraform_${TERRAFORM_VERSION}_linux_amd64.zip \
    && terraform version

# Install AWS SAM CLI (optional, for serverless development)
RUN pip3 install --no-cache-dir aws-sam-cli

# Install AWS CDK (optional, for infrastructure as code)
RUN npm install -g aws-cdk

# Install Docker CLI (for building images in devcontainer)
RUN curl -fsSL https://download.docker.com/linux/debian/gpg | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/debian $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null \
    && apt-get update \
    && apt-get install -y docker-ce-cli docker-buildx-plugin \
    && rm -rf /var/lib/apt/lists/*

# Install Playwright browsers (for local testing)
RUN pip3 install --no-cache-dir playwright \
    && playwright install chromium \
    && playwright install-deps chromium

# Install common Python development tools
RUN pip3 install --no-cache-dir \
    black \
    isort \
    flake8 \
    mypy \
    pytest \
    pytest-asyncio \
    pytest-mock \
    ipython \
    python-dotenv

# Create workspace directory
RUN mkdir -p /workspace

# Set up vscode user permissions
ARG USERNAME=vscode
ARG USER_UID=1000
ARG USER_GID=$USER_UID

# Create the user if it doesn't exist
RUN if ! id -u ${USERNAME} > /dev/null 2>&1; then \
        groupadd --gid $USER_GID $USERNAME \
        && useradd --uid $USER_UID --gid $USER_GID -m $USERNAME \
        && apt-get update \
        && apt-get install -y sudo \
        && echo $USERNAME ALL=\(root\) NOPASSWD:ALL > /etc/sudoers.d/$USERNAME \
        && chmod 0440 /etc/sudoers.d/$USERNAME; \
    fi

# Add vscode user to docker group for Docker socket access
RUN groupadd -f docker && usermod -aG docker ${USERNAME}

# Set working directory
WORKDIR /workspace

# Switch to vscode user
USER ${USERNAME}

# Set up Python virtual environment location
ENV VIRTUAL_ENV=/home/${USERNAME}/.venv
ENV PATH="$VIRTUAL_ENV/bin:$PATH"

# Configure git (will be overridden by user's git config)
RUN git config --global core.autocrlf input \
    && git config --global init.defaultBranch main

# Set up shell aliases
RUN echo 'alias tf="terraform"' >> /home/${USERNAME}/.bashrc \
    && echo 'alias k="kubectl"' >> /home/${USERNAME}/.bashrc \
    && echo 'alias ll="ls -lah"' >> /home/${USERNAME}/.bashrc

# Set the default shell
SHELL ["/bin/bash", "-c"]

CMD ["/bin/bash"]
