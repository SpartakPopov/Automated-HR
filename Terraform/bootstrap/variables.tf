variable "org_id" {
  description = "Numeric organization ID (gcloud organizations list)"
  type        = string
}

variable "billing_account" {
  description = "Billing account ID, format XXXXXX-XXXXXX-XXXXXX"
  type        = string
}

variable "project_id" {
  description = "Globally unique project ID. Cannot be changed later."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "Use 6-30 lowercase letters, digits or hyphens; start with a letter and do not end with a hyphen."
  }
}

variable "region" {
  description = "Default region"
  type        = string
  default     = "europe-west4"
}