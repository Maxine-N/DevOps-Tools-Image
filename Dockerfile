FROM ubuntu:26.04

LABEL description="A Docker image containing all the tools I use for my tasks as a DevOps Engineer."

# Platform detection for multi-architecture support
ARG TARGETPLATFORM
ARG BUILDPLATFORM
RUN echo "Building for $TARGETPLATFORM on $BUILDPLATFORM"

# Set architecture variables based on TARGETPLATFORM
RUN if [ "$TARGETPLATFORM" = "linux/arm64" ] || [ "$TARGETPLATFORM" = "linux/arm64/v8" ]; then \
      echo "arm64" > /tmp/arch && \
      echo "aarch64" > /tmp/arch_alt; \
    else \
      echo "amd64" > /tmp/arch && \
      echo "x86_64" > /tmp/arch_alt; \
    fi
RUN ARCH=$(cat /tmp/arch) && echo "ARCH=$ARCH"
RUN ARCH_ALT=$(cat /tmp/arch_alt) && echo "ARCH_ALT=$ARCH_ALT"

# Infrastructure as code
ARG PACKER_VERSION=1.15.1 # github-releases/hashicorp/packer
ARG TERRAFORM_VERSION=1.10.5 # github-releases/hashicorp/terraform
ARG OPENTOFU_VERSION=1.11.2 # github-releases/opentofu/opentofu

# Kubernetes
ARG CHEZMOI_VERSION=2.66.1 # github-releases/twpayne/chezmoi
ARG TALOSCTL_VERSION=v1.9.3 # github-releases/siderolabs/talos
ARG KUBECTL_VERSION=v1.31.3 # github-releases/kubernetes/kubernetes
ARG KREW_VERSION=v0.4.4 # github-releases/kubernetes-sigs/krew
ARG FLUX_VERSION=2.4.0 # github-releases/fluxcd/flux2
ARG ARGOCD_VERSION=3.3.3 # github-releases/argoproj/argo-cd
ARG HELM_VERSION=3.17.0 # github-releases/helm/helm
ARG DOCKER_CLI_VERSION=28.5.1 # github-tags/docker/cli
ARG VIDDY_VERSION=1.3.0 # github-releases/sachaos/viddy
ARG KIND_VERSION=v0.29.0 # github-releases/kubernetes-sigs/kind
ARG LONGHORNCTL_VERSION=v1.8.0 # github-releases/longhorn/cli
ARG K9S_VERSION=0.50.18 # github-releases/derailed/k9s
ARG SOPS_VERSION=3.9.4 # github-releases/getsops/sops
ARG UV_VERSION=0.12.6 # github-releases/astral-sh/uv

# Public cloud CLIs
ARG HCLOUD_VERSION=1.62.0 # github-releases/hetznercloud/cli
ARG HETZNER_K3S_VERSION=2.5.0 # github-releases/vitobotta/hetzner-k3s
ARG STACKIT_CLI_VERSION=0.78.1 # github-releases/stackitcloud/stackit-cli
ARG AZURE_CLI_VERSION=2.87.0 # github-releases/azure/azure-cli
ARG COPILOT_CLI_VERSION=1.0.54 # github-releases/github/copilot-cli

# Ansible Galaxy
ARG ANSIBLE_COMMUNITY_GENERAL_VERSION=9.1.0

# Install via apt 
RUN apt-get update && apt-get upgrade -y && \
    apt-get install -y --no-install-recommends \
      ansible-core \
      python3 python3-pip python3-virtualenv python3-jmespath \
      git openssl openssh-client openssh-server sshpass gpg gpg-agent age \
      curl zsh tmux nano fonts-firacode ripgrep less \
      apt-transport-https ca-certificates gnupg \
      jq yq fzf kubectx sudo unzip locales && \
    # Clean up
    apt-get clean && rm -rf /var/lib/apt/lists/*

# Set locales
RUN echo "en_US.UTF-8 UTF-8" > /etc/locale.gen && \
    locale-gen && \
    update-locale LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8

ENV LANG=en_US.UTF-8
ENV LC_ALL=en_US.UTF-8

# Download packages from their release websites
RUN ARCH=$(cat /tmp/arch) && ARCH_ALT=$(cat /tmp/arch_alt) && mkdir -p /tmp/downloads/ && cd /tmp/downloads && \
    # chezmoi
    echo "Installing chezmoi for $ARCH" && mkdir -p chezmoi && cd chezmoi && \
    curl -fsSL -o chezmoi.deb https://github.com/twpayne/chezmoi/releases/download/v${CHEZMOI_VERSION}/chezmoi_${CHEZMOI_VERSION}_linux_${ARCH}.deb && \
    dpkg -i chezmoi.deb && \
    # Helm
    echo "Installing helm for $ARCH" && mkdir -p ../helm && cd ../helm && \
    curl -fsSL -o helm.tar.gz https://get.helm.sh/helm-v${HELM_VERSION}-linux-${ARCH}.tar.gz && \
    tar -xzf helm.tar.gz && mv linux-${ARCH}/helm /usr/local/bin/helm && chmod +x /usr/local/bin/helm && \
    # Docker CLI - ARM64 uses arm64, AMD64 uses amd64
    echo "Installing docker-cli for $ARCH" && mkdir -p ../docker-cli && cd ../docker-cli && \
    if [ "$ARCH" = "arm64" ]; then \
      curl -fsSL -o docker-cli.deb https://download.docker.com/linux/ubuntu/dists/noble/pool/stable/arm64/docker-ce-cli_${DOCKER_CLI_VERSION}-1~ubuntu.24.04~noble_arm64.deb; \
    else \
      curl -fsSL -o docker-cli.deb https://download.docker.com/linux/ubuntu/dists/noble/pool/stable/amd64/docker-ce-cli_${DOCKER_CLI_VERSION}-1~ubuntu.24.04~noble_amd64.deb; \
    fi && \
    dpkg -i docker-cli.deb && \
    # Stackit CLI
    echo "Installing stackit-cli for $ARCH" && mkdir -p ../stackit-cli && cd ../stackit-cli && \
    curl -fsSL -o stackit-cli.deb https://github.com/stackitcloud/stackit-cli/releases/download/v${STACKIT_CLI_VERSION}/stackit-cli_${STACKIT_CLI_VERSION}_linux_${ARCH}.deb && \
    dpkg -i stackit-cli.deb && \
    # Copilot CLI
    echo "Installing copilot-cli for $ARCH" && mkdir -p ../copilot-cli && cd ../copilot-cli && \
    if [ "$ARCH" = "arm64" ]; then \
      curl -fsSL -o copilot-cli.tar.gz https://github.com/github/copilot-cli/releases/download/v${COPILOT_CLI_VERSION}/copilot-linux-arm64.tar.gz; \
    else \
      curl -fsSL -o copilot-cli.tar.gz https://github.com/github/copilot-cli/releases/download/v${COPILOT_CLI_VERSION}/copilot-linux-x64.tar.gz; \
    fi && \
    tar -xzf copilot-cli.tar.gz && mv copilot /usr/local/bin/copilot && chmod +x /usr/local/bin/copilot && \
    # Kubectl
    echo "Installing kubectl for $ARCH" && mkdir -p ../kubectl && cd ../kubectl && \
    curl -fsSL -o kubectl https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/${ARCH}/kubectl && \
    mv kubectl /usr/local/bin/kubectl && chmod +x /usr/local/bin/kubectl && \
    # talosctl
    echo "Installing talosctl for $ARCH" && mkdir -p ../talosctl && cd ../talosctl && \
    curl -fsSL -o talosctl https://github.com/siderolabs/talos/releases/download/${TALOSCTL_VERSION}/talosctl-linux-${ARCH} && \
    mv talosctl /usr/local/bin/talosctl && chmod +x /usr/local/bin/talosctl && \
    # Flux
    echo "Installing flux for $ARCH" && mkdir -p ../flux && cd ../flux && \
    curl -fsSL -o flux.tar.gz https://github.com/fluxcd/flux2/releases/download/v${FLUX_VERSION}/flux_${FLUX_VERSION}_linux_${ARCH}.tar.gz && \
    tar -xzf flux.tar.gz && mv flux /usr/local/bin/flux && chmod +x /usr/local/bin/flux && \
    # viddy - uses x86_64/arm64 naming
    echo "Installing viddy for $ARCH" && mkdir -p ../viddy && cd ../viddy && \
    if [ "$ARCH" = "arm64" ]; then \
      curl -fsSL -o viddy.tar.gz https://github.com/sachaos/viddy/releases/download/v${VIDDY_VERSION}/viddy-v${VIDDY_VERSION}-linux-arm64.tar.gz; \
    else \
      curl -fsSL -o viddy.tar.gz https://github.com/sachaos/viddy/releases/download/v${VIDDY_VERSION}/viddy-v${VIDDY_VERSION}-linux-x86_64.tar.gz; \
    fi && \
    tar -xzf viddy.tar.gz && mv viddy /usr/local/bin/viddy && chmod +x /usr/local/bin/viddy && \
    # Argo CD
    echo "Installing argocd for $ARCH" && mkdir -p ../argocd && cd ../argocd && \
    curl -fsSL -o argocd-linux-${ARCH} https://github.com/argoproj/argo-cd/releases/download/v${ARGOCD_VERSION}/argocd-linux-${ARCH} && \
    install -m 555 argocd-linux-${ARCH} /usr/local/bin/argocd && \
    # Longhornctl
    echo "Installing longhornctl & longhornctl-local for $ARCH" && mkdir -p ../longhornctl && cd ../longhornctl && \
    curl -fsSL -o longhornctl https://github.com/longhorn/cli/releases/download/${LONGHORNCTL_VERSION}/longhornctl-linux-${ARCH} && \
    curl -fsSL -o longhornctl-local https://github.com/longhorn/cli/releases/download/${LONGHORNCTL_VERSION}/longhornctl-local-linux-${ARCH} && \
    mv longhornctl longhornctl-local /usr/local/bin/ && chmod +x /usr/local/bin/longhornctl* && \
    # hcloud
    echo "Installing hcloud cli for $ARCH" && mkdir -p ../hcloud && cd ../hcloud && \
    curl -fsSL -o hcloud.tar.gz https://github.com/hetznercloud/cli/releases/download/v${HCLOUD_VERSION}/hcloud-linux-${ARCH}.tar.gz && \
    tar -xzf hcloud.tar.gz && mv hcloud /usr/local/bin/hcloud && chmod +x /usr/local/bin/hcloud && \
    # hetzner-k3s
    echo "Installing hetzner-k3s for $ARCH" && mkdir -p ../hetzner-k3s && cd ../hetzner-k3s && \
    curl -fsSL -o hetzner-k3s https://github.com/vitobotta/hetzner-k3s/releases/download/v${HETZNER_K3S_VERSION}/hetzner-k3s-linux-${ARCH} && \
    mv hetzner-k3s /usr/local/bin/hetzner-k3s && chmod +x /usr/local/bin/hetzner-k3s && \
    # K9s
    echo "Installing k9s for $ARCH" && mkdir -p ../k9s && cd ../k9s && \
    curl -fsSL -o k9s.tar.gz https://github.com/derailed/k9s/releases/download/v${K9S_VERSION}/k9s_Linux_${ARCH}.tar.gz && \
    tar -xzf k9s.tar.gz && mv k9s /usr/local/bin/k9s && chmod +x /usr/local/bin/k9s && \
    # Packer
    echo "Installing packer for $ARCH" && mkdir -p ../packer && cd ../packer && \
    curl -fsSL -o packer.zip https://releases.hashicorp.com/packer/${PACKER_VERSION}/packer_${PACKER_VERSION}_linux_${ARCH}.zip && \
    unzip packer.zip && mv packer /usr/local/bin/packer && chmod +x /usr/local/bin/packer && \
    # Terraform
    echo "Installing terraform for $ARCH" && mkdir -p ../terraform && cd ../terraform && \
    curl -fsSL -o terraform.zip https://releases.hashicorp.com/terraform/${TERRAFORM_VERSION}/terraform_${TERRAFORM_VERSION}_linux_${ARCH}.zip && \
    unzip terraform.zip && mv terraform /usr/local/bin/terraform && chmod +x /usr/local/bin/terraform && \
    # OpenTofu
    echo "Installing opentofu for $ARCH" && mkdir -p ../opentofu && cd ../opentofu && \
    curl -fsSL -o opentofu.zip https://github.com/opentofu/opentofu/releases/download/v${OPENTOFU_VERSION}/tofu_${OPENTOFU_VERSION}_linux_${ARCH}.zip && \
    unzip opentofu.zip && mv tofu /usr/local/bin/tofu && chmod +x /usr/local/bin/tofu && \
    # sops
    echo "Installing sops for $ARCH" && mkdir -p ../sops && cd ../sops && \
    curl -fsSL -o sops https://github.com/getsops/sops/releases/download/v${SOPS_VERSION}/sops-v${SOPS_VERSION}.linux.${ARCH} && \
    mv sops /usr/local/bin/sops && chmod +x /usr/local/bin/sops && \
    # UV
    echo "Installing uv for $ARCH" && mkdir -p ../uv && cd ../uv && \
    curl -fsSL -o uv.tar.gz https://github.com/astral-sh/uv/releases/download/${UV_VERSION}/uv-${ARCH_ALT}-unknown-linux-gnu.tar.gz && \
    tar -xzf uv.tar.gz && mv uv-${ARCH_ALT}-unknown-linux-gnu/uv uv-${ARCH_ALT}-unknown-linux-gnu/uvx /usr/local/bin/ && \
    chmod +x /usr/local/bin/uv /usr/local/bin/uvx && \
    # MinIO client
    echo "Installing mc for $ARCH" && mkdir -p ../minio && cd ../minio && \
    curl -fsSL -o mc https://dl.min.io/client/mc/release/linux-${ARCH}/mc && \
    mv mc /usr/local/bin/mc && chmod +x /usr/local/bin/mc && \
    # Kind
    echo "Installing kind for $ARCH" && mkdir -p ../kind && cd ../kind && \
    curl -fsSL -o kind https://kind.sigs.k8s.io/dl/${KIND_VERSION}/kind-linux-${ARCH} && \
    mv kind /usr/local/bin/kind && chmod +x /usr/local/bin/kind && \
    # Ansible Galaxy
    ansible-galaxy collection install community.general:==${ANSIBLE_COMMUNITY_GENERAL_VERSION} && \
    # Azure CLI
    echo "Installing Azure CLI for $ARCH" && mkdir -p ../azure-cli && cd ../azure-cli && \
    curl -fsSL -o azure-cli.deb https://packages.microsoft.com/repos/azure-cli/pool/main/a/azure-cli/azure-cli_${AZURE_CLI_VERSION}-1~noble_${ARCH}.deb && \
    dpkg -i azure-cli.deb && \
    # Cleanup
    echo "Cleaning up downloads" && \
    rm -rf /tmp/downloads && apt-get clean && rm -rf /var/lib/apt/lists/*

# Install jinja2-cli
RUN sudo pip install jinja2-cli --break-system-packages

ARG USERNAME=user
ARG USER_UID=1010
ARG USER_GID=$USER_UID

RUN groupadd --gid $USER_GID $USERNAME \
 && useradd -m -s /bin/zsh --uid $USER_UID --gid $USER_GID $USERNAME \
 && echo "$USERNAME ALL=(root) NOPASSWD:ALL" > /etc/sudoers.d/$USERNAME \
 && chmod 0440 /etc/sudoers.d/$USERNAME

# Switch to non-root user
USER $USERNAME
WORKDIR /home/$USERNAME

# Oh My Zsh + Krew plugins
RUN ARCH=$(cat /tmp/arch) && echo "Installing ohmyzsh" && mkdir -p ~/downloads/ohmyzsh && cd ~/downloads/ohmyzsh && \
    curl -fsSL -o install.sh https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh && \
    sh install.sh && mkdir -p ~/.oh-my-zsh/custom/completions && mkdir -p ~/.oh-my-zsh/custom/plugins \
    # ohmyzsh - fzf-zsh 
    echo "Installing ohmyzsh - fzf-zsh" && \
    git clone --depth 1 https://github.com/unixorn/fzf-zsh-plugin.git ~/.oh-my-zsh/custom/plugins/fzf-zsh-plugin && \
    # ohmyzsh - kubectx
    echo "Installing ohmyzsh - kubectx" && \
    git clone --depth 1 https://github.com/ahmetb/kubectx.git ~/.kubectx && \
    mv ~/.kubectx/completion/_kubectx.zsh ~/.oh-my-zsh/custom/completions/_kubectx.zsh && \
    mv ~/.kubectx/completion/_kubens.zsh ~/.oh-my-zsh/custom/completions/_kubens.zsh && \
    rm -rf ~/.kubectx && \
    # krew
    echo "Installing krew for $ARCH" && mkdir -p ~/downloads/krew && cd ~/downloads/krew && \
    curl -fsSL -o krew.tar.gz https://github.com/kubernetes-sigs/krew/releases/download/${KREW_VERSION}/krew-linux_${ARCH}.tar.gz && \
    tar -xzf krew.tar.gz && ./krew-linux_${ARCH} install krew && \
    export PATH="${KREW_ROOT:-$HOME/.krew}/bin:$PATH" && \
    kubectl krew install stern explore node-shell ctx ns && \
    rm -rf ~/downloads

# Zsh completions
RUN echo "source <(kubectl completion zsh)" >> ~/.zsh_completion && \
    echo "source <(talosctl completion zsh)" >> ~/.zsh_completion && \
    echo "source <(flux completion zsh)" >> ~/.zsh_completion && \
    echo "source <(helm completion zsh)" >> ~/.zsh_completion && \
    echo "source <(k9s completion zsh)" >> ~/.zsh_completion && \
    echo "source <(hcloud completion bash)" >> ~/.zsh_completion && \
    echo "complete -C /usr/local/bin/terraform terraform" >> ~/.zsh_completion && \
    echo "complete -C /usr/local/bin/packer packer" >> ~/.zsh_completion && \
    echo "complete -C /usr/local/bin/tofu tofu" >> ~/.zsh_completion && \
    echo "source <(uv generate-shell-completion zsh)" >> ~/.zsh_completion

CMD ["/bin/zsh"]
