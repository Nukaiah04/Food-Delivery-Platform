# Terraform: automatic Compute Engine infrastructure

Terraform now creates the TasteBite environment from zero:

- API enablement
- Artifact Registry Docker repository
- a dedicated VM service account with Artifact Registry Reader
- a dedicated Cloud Build deploy service account and IAM roles
- static external IP address
- port 80 firewall rule
- e2-micro Compute Engine VM
- VM metadata startup script that installs Docker/Nginx and creates the container deployment command

## Important before the first apply

The old VM must be absent. Terraform will create a fresh VM named `tastebite-vm` and reserve a new IP. The state bucket is a one-time bootstrap resource because Terraform cannot use a bucket as a remote backend before the bucket exists.

## 1. One-time state bucket

Run this in Cloud Shell. The bucket name must be globally unique.

```bash
PROJECT_ID=food-delivery-platform-503210
STATE_BUCKET="${PROJECT_ID}-tastebite-tfstate-UNIQUE_SUFFIX"
gcloud storage buckets create "gs://${STATE_BUCKET}" --location=us-central1 --uniform-bucket-level-access
gcloud storage buckets update "gs://${STATE_BUCKET}" --versioning
```

## 2. Provision infrastructure with Terraform

Clone or update the GitHub repository in Cloud Shell, then run:

```bash
cd ~/YOUR_GITHUB_REPOSITORY/terraform
cp terraform.tfvars.example terraform.tfvars
cp backend.tf.example backend.tf
terraform init -backend-config="bucket=${STATE_BUCKET}"
terraform fmt
terraform validate
terraform plan
terraform apply
```

Type `yes` when prompted. Terraform prints the new external IP and Cloud Build deployer service account.

## 3. Configure the application Cloud Build trigger

Cloud Build must run the application `cloudbuild.yaml` as the Terraform-created deploy identity. In **Cloud Build ? Triggers ? your application trigger ? Edit**:

- Select **Service account**: `tastebite-cloudbuild@YOUR_PROJECT_ID.iam.gserviceaccount.com`
- Keep build config path: `cloudbuild.yaml`
- Keep the branch filter: `^main$`
- Set substitutions: `_REGION=us-central1`, `_REPOSITORY=tastebite`, `_IMAGE_NAME=tastebite`, `_VM_NAME=tastebite-vm`, `_VM_ZONE=us-central1-a`.

The Cloud Build GitHub App connection is a one-time interactive authorization; Terraform cannot complete that browser authorization by itself. After it is connected, pushes to `main` build and deploy the container automatically.

## 4. Optional fully automated infrastructure applies

Create a separate Cloud Build trigger for `terraform/cloudbuild.infrastructure.yaml`. Set its `_TF_STATE_BUCKET` substitution to your state bucket. Restrict that trigger to an `infra/**` branch/path or require approval because it runs `terraform apply`.

## Destroying the environment

```bash
cd ~/YOUR_GITHUB_REPOSITORY/terraform
terraform destroy
```

This deletes the VM, external IP, firewall, Artifact Registry repository, and identities managed by Terraform. It does not delete the Terraform state bucket automatically.