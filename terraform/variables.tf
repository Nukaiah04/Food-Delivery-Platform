variable "project_id" {
  type        = string
  description = "The GCP Project ID"
  default     = "food-delivery-platform-503210"
}

variable "region" {
  type        = string
  description = "The GCP Region"
  default     = "us-central1"
}

variable "zone" {
  type        = string
  description = "The GCP Zone"
  default     = "us-central1-a"
}

variable "artifact_repository" {
  type        = string
  description = "The Artifact Registry Repository ID"
  default     = "tastebite"
}

variable "network" {
  type        = string
  description = "VPC network name"
  default     = "default"
}

variable "vm_name" {
  type        = string
  description = "Name of the compute instance"
  default     = "tastebite-app"
}

variable "machine_type" {
  type        = string
  description = "GCP Machine Type"
  default     = "e2-medium"
}
