output "vpc_id" {
  value = google_compute_network.vpc.id
}

output "vpc_name" {
  value = google_compute_network.vpc.name
}

output "gke_subnet_id" {
  value = google_compute_subnetwork.gke.id
}

output "gke_subnet_name" {
  value = google_compute_subnetwork.gke.name
}

output "workplace_subnet_id" {
  value = google_compute_subnetwork.workplace.id
}

output "pods_range_name" {
  value = "pods"
}

output "services_range_name" {
  value = "services"
}

output "gke_master_cidr" {
  value = var.gke_master_cidr
}

output "workplace_tag_key_id" {
  value = google_tags_tag_key.workplace_state.id
}

output "quarantine_tag_id" {
  value = google_tags_tag_value.quarantine.id
}

output "compliant_tag_id" {
  value = google_tags_tag_value.compliant.id
}

output "psa_network_id" {
  value      = google_compute_network.vpc.id
  depends_on = [google_service_networking_connection.psa]
}