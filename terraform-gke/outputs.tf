output "cluster_name" { value = google_container_cluster.tastebite.name }
output "cluster_location" { value = google_container_cluster.tastebite.location }
output "cloudbuild_service_account" { value = google_service_account.cloudbuild.email }