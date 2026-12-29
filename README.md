# CloudScale on Azure Container Instances

**Project 2: Infrastructure as Code with Terraform and Azure ACI**
Cloud Computing & DevOps Engineering, LIMU

| Author | Student ID |
|---|---|
| Muad Aladl | 3719 |

- **Repository:** https://github.com/muad03/cloudscale-aci
- **Docker Hub image:** https://hub.docker.com/r/muad03/cloudscale-aci
- **Website:** http://muad-aladl-proj2.denmarkeast.azurecontainer.io

## 1. Description

A small web page runs in a Docker container on Azure Container Instances (ACI). ACI runs a container directly, so there is no virtual machine to create or update.

Terraform creates the Azure resources from code. GitHub Actions shows the Terraform plan on every pull request, and applies it after a push to `main` only when a person approves.

## 2. Architecture

![Architecture diagram](docs/architecture.svg)

| Part | What it does |
|---|---|
| Docker image | Packs the page together with the nginx web server |
| Docker Hub | Stores the image publicly, so Azure can download it |
| Terraform | Creates the resource group and the container from code |
| Azure Storage | Keeps the Terraform state, shared by the laptop and GitHub |
| GitHub Actions | Checks the code, plans on pull requests, applies after approval |
| Azure Container Instances | Runs the container on a public address |

## 3. Files

| File | Purpose |
|---|---|
| `index.html` | The web page |
| `Dockerfile` | How to build the image |
| `providers.tf` | Azure provider and remote state |
| `variables.tf` | 5 values that can be changed, such as the region and image version |
| `main.tf` | The Azure resources and their tags |
| `outputs.tf` | 4 values printed at the end, such as the website address |
| `.github/workflows/terraform.yml` | The CI/CD pipeline |
| `scripts/` | Two setup scripts that run once |

`main.tf` has no custom script. The script in the handout installs Docker on a virtual machine, and ACI does not use one.

## 4. Build and push the Docker image

```bash
docker build --platform linux/amd64 --provenance=false -t muad03/cloudscale-aci:v1 .
docker run --rm -p 8080:80 muad03/cloudscale-aci:v1   # test on http://localhost:8080
docker login
docker push muad03/cloudscale-aci:v1
```

Every version gets a new tag (`v1`, `v2`). Terraform then sees a changed value and replaces the container.

## 5. Terraform setup

Requirements: Azure CLI (`az login`), Terraform and an Azure subscription. Azure Cloud Shell has all of them.

```bash
bash scripts/1-create-state-container.sh   # once: private storage for the state
terraform init                             # download the Azure provider, connect to the state
terraform plan -out=project2.tfplan        # show what will change
terraform apply project2.tfplan            # create it
```

The region is `denmarkeast` because the Azure for Students policy on this account allows only a few regions.

## 6. GitHub Actions workflow

| Job | When | What it does |
|---|---|---|
| Check image and code | Pull request and push to `main` | Builds the image, opens the page, runs `fmt` and `validate` |
| Terraform plan | Pull request | Shows the changes, changes nothing |
| Terraform apply | Push to `main` | Waits for approval, applies, then checks the website |

Changes to documentation only do not start the workflow.

**Manual approval:** the apply job uses the `production` environment, which has a required reviewer. The job does not start until the reviewer approves it.

**Login to Azure:** three GitHub Secrets hold the client, tenant and subscription IDs. There is no password. GitHub gives each job a short-lived token (OpenID Connect), and Azure accepts it only from this repository's pull requests and `production` environment. This identity can change only this project's resource group and its state container.

Setup, once, after the first `terraform apply`:

```bash
bash scripts/2-connect-github.sh
```

The `production` environment and its reviewer are set in the repository under **Settings > Environments**.

## 7. Step-by-step solution

### Step 1: Build the image

`docker build` follows the `Dockerfile`: it starts from `nginx:alpine` and copies the page into it.

![Docker build](docs/screenshots/01-docker-build.png)

### Step 2: Push the image to Docker Hub

![Docker push](docs/screenshots/02-docker-push.png)

### Step 3: Plan

The plan lists two resources to add: the resource group and the container.

![Terraform plan](docs/screenshots/03-terraform-plan.png)

### Step 4: Apply

Terraform creates both resources and prints the website address. The subscription ID is covered in the picture.

![Terraform apply](docs/screenshots/04-terraform-apply.png)

### Step 5: Open a pull request

[Pull request 1](https://github.com/muad03/cloudscale-aci/pull/1) changes the page to version 2. GitHub Actions runs the plan and changes nothing.

![Plan job on the pull request](docs/screenshots/05a-plan-on-pull-request.png)

The image changes from `v1` to `v2`. Terraform must replace the container, so the plan shows 1 to add and 1 to destroy. The website is offline for a short time during the replacement.

![Plan result](docs/screenshots/05b-plan-result.png)

### Step 6: Merge and approve

After the merge, the apply job waits. It runs after the reviewer approves it.

![Approved deployment](docs/screenshots/06a-approved.png)

The apply finished, and the last step checked that the website answers.

![Successful apply](docs/screenshots/06b-apply-succeeded.png)

### Step 7: Open the website

![Website](docs/screenshots/07-website.png)

### Step 8: Check the resources in the Azure Portal

![Azure Portal](docs/screenshots/08-azure-portal.png)

## 8. Remove everything

```bash
terraform destroy
```
