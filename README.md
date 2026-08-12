# 🍕 TasteBite - Food Delivery Platform

A full-stack web application for online food ordering, featuring user authentication, menu catalog browsing, cart management, checkout, and order tracking APIs.

---

## 🌐 Live Demo
- **Deployed App:** [http://35.244.52.86:8000/](http://35.244.52.86:8000/)

---

## 🛠️ Features
- **User Authentication:** Sign up, log in, and secure session management.
- **Menu & Catalog:** Dynamic categories, item details, and pricing.
- **Order Management:** Add to cart, checkout flow, and authenticated order endpoints.
- **Cloud Native Infrastructure:** Containerized with Docker and deployed to Google Kubernetes Engine (GKE).

---

## 🚀 Quick Start (Local Development)

### Prerequisites
- [Node.js](https://nodejs.org/) (v16 or higher)
- [npm](https://www.npmjs.com/)

### Running Locally
1. Clone the repository:
   ```bash
   git clone [https://github.com/Nukaiah04/Food-Delivery-Platform.git](https://github.com/Nukaiah04/Food-Delivery-Platform.git)
   cd Food-Delivery-Platform
Install dependencies:

Bash
npm install
Start the application:

Bash
npm start
Open http://localhost:8000 in your browser.

Demo Credentials:

Email: demo@tastebite.in

Password: welcome123

☁️ Deployment on Google Kubernetes Engine (GKE)
This project includes Kubernetes manifests and Terraform configurations to deploy to GKE Autopilot or Standard GKE clusters.

Prerequisites
Google Cloud SDK (gcloud CLI)

kubectl

Docker

Step 1: Set Up GCP & Build Image
Authenticate with Google Cloud:

Bash
gcloud auth login
gcloud config set project YOUR_PROJECT_ID
Enable Required Cloud APIs:

Bash
gcloud services enable container.googleapis.com artifactregistry.googleapis.com cloudbuild.googleapis.com
Build & Push Docker Image via Cloud Build:

Bash
gcloud builds submit --tag gcr.io/YOUR_PROJECT_ID/tastebite:v1 .
Step 2: Provision Infrastructure with Terraform (Optional)
If you are using the included Infrastructure as Code (IaC) setup in terraform-gke/:

Bash
cd terraform-gke
terraform init
terraform plan
terraform apply
Step 3: Deploy to GKE
Connect kubectl to your GKE cluster:

Bash
gcloud container clusters get-credentials YOUR_CLUSTER_NAME --region YOUR_REGION
Apply Kubernetes Manifests:

Bash
kubectl apply -f k8s/
Verify Deployment & External IP:

Bash
kubectl get pods
kubectl get services
The live deployment is accessible at: http://35.244.52.86:8000/

📂 Repository Structure
Plaintext
├── docs/                 # Documentation & Architecture diagrams
├── k8s/                  # Kubernetes manifests (Deployment, Service, Ingress)
├── ops/                  # Operations & CI/CD scripts
├── terraform-gke/        # Terraform IaC for GKE provisioning
├── Dockerfile            # Container configuration
├── cloudbuild.gke.yaml   # Google Cloud Build pipeline definition
├── server.js             # Application entry point
└── package.json          # Node.js dependencies
🛡️ License
Distributed under the MIT License. See LICENSE for more information.


***

### Next Step in GitHub:
Select all the current text in your editor
