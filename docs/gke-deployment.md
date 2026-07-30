# Deploy TasteBite on GKE Autopilot

This deployment is separate from the old Compute Engine setup. It creates an Autopilot GKE cluster using Terraform and deploys the application from Cloud Build.

## Cost notice

GKE provides $74.40 per billing account each month toward one Autopilot or zonal Standard cluster management fee. Autopilot pods and the public LoadBalancer can still incur charges. Create a billing budget before applying Terraform.

## 1. Push the GKE files

```bash
git add k8s terraform-gke cloudbuild.gke.yaml
git commit -m "Add GKE Autopilot deployment"
git push origin main
```

## 2. Create the cluster with Terraform

From Cloud Shell, update your clone and run:

```bash
cd ~/Food-Delivery-Platform
git pull origin main
cd terraform-gke
cp terraform.tfvars.example terraform.tfvars
cp backend.tf.example backend.tf
terraform init -backend-config="bucket=food-delivery-platform-503210-tastebite-tfstate-nukaiah28"
terraform fmt
terraform validate
terraform plan
terraform apply
```

Terraform prints `cluster_name` and `cluster_location` when successful.

## 3. Configure the Cloud Build trigger

Create a new Cloud Build trigger for application deployment:

- Branch: `^main$`
- Build config: `cloudbuild.gke.yaml`
- Service account: `the `cloudbuild_service_account` value printed by `terraform output -raw cloudbuild_service_account``
- Substitutions: `_REGION=us-central1`, `_REPOSITORY=tastebite`, `_IMAGE_NAME=tastebite`, `_GKE_CLUSTER=tastebite-gke`, `_GKE_LOCATION=us-central1`

The GitHub-to-Cloud-Build connection is a one-time interactive authorization. Once the trigger exists, each push to `main` builds the container, pushes it to Artifact Registry, and updates the Kubernetes Deployment.

## 4. Obtain the public service address

```bash
gcloud container clusters get-credentials tastebite-gke --location=us-central1 --project=food-delivery-platform-503210
kubectl get service tastebite --namespace=tastebite --watch
```

Wait for `EXTERNAL-IP` to have a value, then open `http://EXTERNAL-IP`.

## Cleanup

```bash
cd ~/Food-Delivery-Platform/terraform-gke
terraform destroy
```

This deletes the GKE cluster. Deleting the Service or cluster releases the associated load balancer address.