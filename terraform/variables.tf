variable "project_id" { type = string }
variable "region" { type = string, default = "us-central1" }
variable "zone" { type = string, default = "us-central1-a" }
variable "vm_name" { type = string, default = "tastebite-vm" }
variable "machine_type" { type = string, default = "e2-micro" }
variable "artifact_repository" { type = string, default = "tastebite" }
variable "image_name" { type = string, default = "tastebite" }
variable "network" { type = string, default = "default" }