terraform {
  backend "gcs" {
    bucket = "tfstate-tastebite-app-2026"
    prefix = "terraform/state"
  }
}