data "google_project" "current" {}

resource "google_project_service" "gke" {
  project            = var.project_id
  service            = "container.googleapis.com"
  disable_on_destroy = false
}

resource "google_service_account" "gke_nodes" {
  account_id   = "tastebite-gke-nodes"
  display_name = "TasteBite GKE Autopilot nodes"
}

resource "google_project_iam_member" "node_role" {
  project = var.project_id
  role    = "roles/container.defaultNodeServiceAccount"
  member  = "serviceAccount:${google_service_account.gke_nodes.email}"
}


resource "google_project_iam_member" "node_artifact_registry_reader" {
  project = var.project_id
  role    = "roles/artifactregistry.reader"
  member  = "serviceAccount:${google_service_account.gke_nodes.email}"
}
resource "google_service_account" "cloudbuild" {
  account_id   = "tastebite-gke-cloudbuild"
  display_name = "TasteBite GKE Cloud Build deployer"
}

resource "google_project_iam_member" "cloudbuild_permissions" {
  for_each = toset([
    "roles/artifactregistry.writer",
    "roles/container.developer",
    "roles/cloudbuild.builds.builder",
    "roles/logging.logWriter"
  ])
  project = var.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.cloudbuild.email}"
}

resource "google_container_cluster" "tastebite" {
  name             = var.cluster_name
  location         = var.region
  enable_autopilot = true
  deletion_protection = false

  release_channel { channel = "REGULAR" }

  cluster_autoscaling {
    auto_provisioning_defaults {
      service_account = google_service_account.gke_nodes.email
    }
  }

  depends_on = [google_project_service.gke, google_project_iam_member.node_role]
}