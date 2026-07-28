locals {
  required_apis = toset([
    "artifactregistry.googleapis.com",
    "cloudbuild.googleapis.com",
    "compute.googleapis.com",
    "iamcredentials.googleapis.com"
  ])
  cloudbuild_sa = "${data.google_project.current.number}@cloudbuild.gserviceaccount.com"
}

data "google_project" "current" {}

resource "google_project_service" "api" {
  for_each           = local.required_apis
  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}

resource "google_artifact_registry_repository" "tastebite" {
  location      = var.region
  repository_id = var.artifact_repository
  description   = "TasteBite Docker images"
  format        = "DOCKER"
  depends_on    = [google_project_service.api]
}

resource "google_service_account" "vm" {
  account_id   = "tastebite-vm"
  display_name = "TasteBite Compute Engine VM"
}

resource "google_service_account" "cloudbuild" {
  account_id   = "tastebite-cloudbuild"
  display_name = "TasteBite Cloud Build deployer"
}

resource "google_artifact_registry_repository_iam_member" "vm_pull" {
  location   = google_artifact_registry_repository.tastebite.location
  repository = google_artifact_registry_repository.tastebite.name
  role       = "roles/artifactregistry.reader"
  member     = "serviceAccount:${google_service_account.vm.email}"
}

resource "google_project_iam_member" "cloudbuild_permissions" {
  for_each = toset([
    "roles/artifactregistry.writer",
    "roles/compute.viewer",
    "roles/compute.instanceAdmin.v1",
    "roles/compute.osAdminLogin",
    "roles/cloudbuild.builds.builder",
    "roles/logging.logWriter"
  ])
  project = var.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.cloudbuild.email}"
}

resource "google_compute_address" "tastebite" {
  name   = "tastebite-ip"
  region = var.region
}

resource "google_compute_firewall" "http" {
  name    = "allow-tastebite-http"
  network = var.network
  allow {
    protocol = "tcp"
    ports    = ["80"]
  }
  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["tastebite-http"]
}

resource "google_compute_instance" "tastebite" {
  name         = var.vm_name
  machine_type = var.machine_type
  zone         = var.zone
  tags         = ["tastebite-http"]

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
      size  = 30
    }
  }

  network_interface {
    network = var.network
    access_config {
      nat_ip = google_compute_address.tastebite.address
    }
  }

  service_account {
    email  = google_service_account.vm.email
    scopes = ["cloud-platform"]
  }

  metadata_startup_script = file("${path.module}/../ops/startup.sh")

  depends_on = [
    google_project_service.api,
    google_artifact_registry_repository_iam_member.vm_pull
  ]
}