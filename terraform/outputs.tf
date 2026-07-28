output "vm_name" { value = google_compute_instance.tastebite.name }
output "vm_external_ip" { value = google_compute_address.tastebite.address }
output "artifact_registry_repository" { value = google_artifact_registry_repository.tastebite.id }
output "cloudbuild_service_account" { value = google_service_account.cloudbuild.email }