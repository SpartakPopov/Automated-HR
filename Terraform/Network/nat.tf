resource "google_compute_router" "nat_router" {
  project = var.project_id
  name    = "nat-router"
  region  = var.region
  network = google_compute_network.vpc.id
}

resource "google_compute_router_nat" "workplace_nat" {
  project                            = var.project_id
  name                               = "workplace-nat"
  router                             = google_compute_router.nat_router.name
  region                             = var.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"

  subnetwork {
    name = google_compute_subnetwork.workplace.name
    source_ip_ranges_to_nat = [
      "ALL_IP_RANGES"
    ]
  }

  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}