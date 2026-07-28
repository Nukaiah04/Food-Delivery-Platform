terraform {
  backend "gcs" {
    # Do not commit the real bucket name here.
    # Initialize with: terraform init -backend-config="bucket=YOUR_BUCKET_NAME"
    prefix = "tastebite/terraform/state"
  }
}