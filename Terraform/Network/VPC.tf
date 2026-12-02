resource "google_compute_network" "vpc" {
  project                 = var.project_id
  name                    = "innovatech-vpc"
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"

  network_firewall_policy_enforcement_order = "AFTER_CLASSIC_FIREWALL"
}

resource "google_compute_subnetwork" "gke" {
  project                  = var.project_id
  name                     = "gke-subnet"
  region                   = var.region
  network                  = google_compute_network.vpc.id
  ip_cidr_range            = var.gke_subnet_cidr
  private_ip_google_access = true // needed for private nodes (firewall rule 3)

  secondary_ip_range {
    range_name    = "pods"
    ip_cidr_range = var.gke_pods_cidr
  }
  secondary_ip_range {
    range_name    = "services"
    ip_cidr_range = var.gke_services_cidr
  }
}

resource "google_compute_subnetwork" "workplace" {
  project                  = var.project_id
  name                     = "workplace-subnet"
  region                   = var.region
  network                  = google_compute_network.vpc.id
  ip_cidr_range            = var.workplace_subnet_cidr
  private_ip_google_access = true // needed for private nodes 
}