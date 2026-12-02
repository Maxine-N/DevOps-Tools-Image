
# DevOps Docker Image

## Description
This Docker image includes a collection of tools that I regularly use as a DevOps Engineer. The image is available [on the GitHub Container Registry (GHCR)](https://github.com/Maxine-N/DevOps-Tools-Image/pkgs/container/devops-tools-image) and can be pulled using the command:
```sh
docker pull ghcr.io/maxine-n/devops-tools-image:main
```
A sample [docker-compose.yml](docker-compose.example.yaml) is also provided, which includes mounts for SSH and Kubernetes configurations, allowing you to use the configurations from your host system.

## Version Management
Most tool versions in this image are managed by [Renovate](https://renovatebot.com), which automatically creates pull requests when new versions become available.

## Included Tools
Tools marked with an asterisk (*) include completions.

### Shell
- [zsh](https://www.zsh.org)
- [ohmyzsh](https://ohmyz.sh)

### Infrastructure as Code (IaC) Tools
- [Ansible](https://www.ansible.com)
- [Packer](https://www.packer.io)*
- [Terraform](https://www.terraform.io)*
- [OpenTofu](https://opentofu.org)*

### Kubernetes Tools
- [Kubectl](https://kubernetes.io/de/docs/reference/kubectl)*
  - [Kubectx](https://kubectx.dev)*
  - [Krew](https://krew.sigs.k8s.io)*
- [Talos](https://www.talos.dev/)
- [Flux](https://fluxcd.io)*
- [Helm](https://helm.sh)*
- [K9s](https://k9scli.io)*
- [Kind](https://kind.sigs.k8s.io)

### Cloud & Infrastructure CLIs
- [hcloud](https://github.com/hetznercloud/cli)*
- [stackit-cli](https://github.com/stackitcloud/stackit-cli)
- [azure-cli](https://github.com/Azure/azure-cli)
- [argocd](https://argo-cd.readthedocs.io)
- [longhornctl](https://longhorn.io)
- [talosctl](https://www.talos.dev/docs/v1.9/)

### Utility and Other Tools
- [chezmoi](https://www.chezmoi.io)
- [sops](https://getsops.io)
- [age](https://age-encryption.org)
- [docker-cli](https://www.docker.com)
- [viddy](https://github.com/sachaos/viddy)
- [mc (MinIO client)](https://min.io)
- [jinja2-cli](https://github.com/pallets/jinja)
- [uv](https://docs.astral.sh/uv/)*

## How to Use This Image 
### As a VSCode devcontainer
For running it as a devcontainer see the dedicated documentation: [devcontainer.md](docs/devcontainer.md)
### With Docker Compose
1. Copy the [docker-compose.example.yaml](docker-compose.example.yaml) file to your local environment and rename it to `docker-compose.yaml`.
1. Run the container:
    ```sh
    docker-compose run app
    ```
1. Source ~/.zsh_completion
    ```sh
    source ~/.zsh_completion
    ```
1. Start using your DevOps tools as needed.

Sourcing `~/.zsh_completion` can of course also be automated by including it in your `.zshrc` and mounting a persistent version of your `.zshrc`. 

## Multi-Architecture Support
This Docker image now supports both **AMD64 (x86-64)** and **ARM64 (Apple Silicon)** architectures. The Dockerfile automatically detects the target platform and downloads the correct binaries for your architecture.

The publishing workflow builds each architecture on a native GitHub-hosted runner and combines the images under the same tags. Pull requests build both architectures without pushing. The digest and manifest scripts are in [`.github/scripts/docker-publish/`](.github/scripts/docker-publish/).

### Building for Different Architectures
The `docker-compose.yaml` file is configured to support multi-platform builds using Docker BuildX:

**For AMD64:**
```sh
docker buildx build --platform linux/amd64 -t devops-tools:amd64 .
```

**For ARM64 (Apple Silicon):**
```sh
docker buildx build --platform linux/arm64 -t devops-tools:arm64 .
```

**For both architectures simultaneously:**
```sh
docker buildx build --platform linux/amd64,linux/arm64 -t devops-tools:latest .
```

If you don't have BuildX configured, you can set it up with:
```sh
docker buildx create --driver docker-container --use --name multiplatform-builder
```

### Tips and tricks

For example by adding this to your docker-compose.yaml
```yaml
- type: bind
  source: ~/.zshrc
  target: /home/user/.zshrc
  read_only: false
```
It's also a good idea to persist the `.zsh_history`:
```yaml
- type: bind
  source: ~/.zsh_history
  target: /home/user/.zsh_history
  read_only: false
```

## License
This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for more details.