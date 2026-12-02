locals {
  labels = {
    app = "hr-platform"
    env = "dev"
  }


  apis = [
    "cloudresourcemanager.googleapis.com",
    "serviceusage.googleapis.com",
    "cloudbilling.googleapis.com",
    "iam.googleapis.com",
    "compute.googleapis.com",
    "storage.googleapis.com",


    "servicenetworking.googleapis.com", # Private Service Access for Cloud SQL
    "dns.googleapis.com",               # Private Google Access DNS zones

    # Container platform
    "container.googleapis.com",
    "artifactregistry.googleapis.com",

    # Database
    "sqladmin.googleapis.com",
    "secretmanager.googleapis.com",

    # Used by IAM / later stacks
    "iap.googleapis.com",
    "oslogin.googleapis.com",
    "logging.googleapis.com",
    "monitoring.googleapis.com",
  ]
}

# the project created inside the organization with billing
resource "google_project" "this" {
  name            = "Innovatech HR"
  project_id      = var.project_id
  org_id          = var.org_id
  billing_account = var.billing_account
  labels          = local.labels

  auto_create_network = false
}

resource "google_project_service" "apis" {
  for_each = toset(local.apis)

  project            = google_project.this.project_id
  service            = each.value
  disable_on_destroy = false
}

# bucket that stores the Terraform state of every stack
resource "google_storage_bucket" "tfstate" {
  project  = google_project.this.project_id
  name     = "${var.project_id}-tfstate"
  location = var.region
  labels   = local.labels

  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  versioning {
    enabled = true
  }

  lifecycle {
    prevent_destroy = true
  }

  depends_on = [google_project_service.apis]
}