locals {
  private_google_ips = ["199.36.153.8", "199.36.153.9", "199.36.153.10", "199.36.153.11"]
} // google fixed ips

// all nessessary later on because gcp apparently made everything work with dns rather than the ips
resource "google_dns_managed_zone" "googleapis" {
  project    = var.project_id
  name       = "pga-googleapis"
  dns_name   = "googleapis.com."
  visibility = "private"

  private_visibility_config {
    networks {
      network_url = google_compute_network.vpc.id
    }
  }
}

// just for private.googleapis.com  
resource "google_dns_record_set" "googleapis_a" {
  project      = var.project_id
  managed_zone = google_dns_managed_zone.googleapis.name
  name         = "private.googleapis.com."
  type         = "A"
  ttl          = 300
  rrdatas      = local.private_google_ips
}

// every other domain
resource "google_dns_record_set" "googleapis_b" {
  project      = var.project_id
  managed_zone = google_dns_managed_zone.googleapis.name
  name         = "*.googleapis.com."
  type         = "CNAME"
  ttl          = 300
  rrdatas      = ["private.googleapis.com."]
}

// for pulling images from gcr when nodes start
resource "google_dns_managed_zone" "gcr" {
  project    = var.project_id
  name       = "pga-gcr"
  dns_name   = "gcr.io."
  visibility = "private"

  private_visibility_config {
    networks {
      network_url = google_compute_network.vpc.id
    }
  }
}

// bare domain
resource "google_dns_record_set" "gcr_a" {
  project      = var.project_id
  managed_zone = google_dns_managed_zone.gcr.name
  name         = "gcr.io."
  type         = "A"
  ttl          = 300
  rrdatas      = local.private_google_ips
}


resource "google_dns_record_set" "gcr_p" {
  project      = var.project_id
  managed_zone = google_dns_managed_zone.gcr.name
  name         = "*.gcr.io."
  type         = "CNAME"
  ttl          = 300
  rrdatas      = ["gcr.io."]
}

// for pulling app images from artifact registry on node start
resource "google_dns_managed_zone" "pkg_dev" {
  project    = var.project_id
  name       = "pga-pkg-dev"
  dns_name   = "pkg.dev."
  visibility = "private"

  private_visibility_config {
    networks {
      network_url = google_compute_network.vpc.id
    }
  }
}

// bare domain
resource "google_dns_record_set" "pkg_dev_a" {
  project      = var.project_id
  managed_zone = google_dns_managed_zone.pkg_dev.name
  name         = "pkg.dev."
  type         = "A"
  ttl          = 300
  rrdatas      = local.private_google_ips
}


resource "google_dns_record_set" "pkg_dev_b" {
  project      = var.project_id
  managed_zone = google_dns_managed_zone.pkg_dev.name
  name         = "*.pkg.dev."
  type         = "CNAME"
  ttl          = 300
  rrdatas      = ["pkg.dev."]
}