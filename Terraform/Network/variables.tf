variable "project_id" {
  type = string
}

variable "region" {
  type = string
}

variable "gke_node_sa_email" {
  description = "GKE node service account email"
  type        = string
}

variable "gke_subnet_cidr" {
  default = "10.10.0.0/24"
}

variable "gke_pods_cidr" {
  default = "10.12.0.0/18" // 64 nodes
}
variable "workplace_subnet_cidr" {
  default = "10.20.0.0/24"
}
variable "gke_services_cidr" {
  default = "10.13.0.0/24"
}

variable "gke_master_cidr" {
  description = "GKE control plane private range"
  default     = "172.16.0.0/28"
}

variable "psa_address" {
  default = "10.30.0.0"
}

variable "psa_prefix_length" {
  default = 20
}
