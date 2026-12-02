locals {
  psa_cidr       = "${var.psa_address}/${var.psa_prefix_length}"
  private_google = "199.36.153.8/30" # private.googleapis.com (see dns.tf)
}

////
resource "google_tags_tag_key" "workplace_state" {
  parent = "projects/${var.project_id}"
  short_name = "workplace-state"
  purpose    = "GCE_FIREWALL"
  purpose_data = {
    network = "${var.project_id}/${google_compute_network.vpc.name}"
  }
}

resource "google_tags_tag_value" "quarantine" {
  parent     = google_tags_tag_key.workplace_state.id
  short_name = "quarantine"
}

resource "google_tags_tag_value" "compliant" {
  parent     = google_tags_tag_key.workplace_state.id
  short_name = "compliant"
}
////

resource "google_compute_network_firewall_policy" "main" {
  project = var.project_id
  name    = "main-firewall-policy"
}

resource "google_compute_network_firewall_policy_association" "main" {
  project           = var.project_id
  name              = "innovatech-vpc"
  attachment_target = google_compute_network.vpc.id
  firewall_policy   = google_compute_network_firewall_policy.main.name
}

resource "google_compute_network_firewall_policy_rule" "rule1_lb_to_gke" {
  project                 = var.project_id
  firewall_policy         = google_compute_network_firewall_policy.main.name
  rule_name               = "rule1-lb-to-gke"
  priority                = 1000
  direction               = "INGRESS"
  action                  = "allow"
  enable_logging          = true
  target_service_accounts = [var.gke_node_sa_email] // sa_email is how GCP manages service accounts. So every service account is identified by an address that looks like an email so google just calls it an email apparently
  // example: gke-nodes@projectname.iam.gserviceaccount.com
  match {
    src_ip_ranges = ["130.211.0.0/22", "35.191.0.0/16"]
    layer4_configs {
      ip_protocol = "tcp"
      ports       = ["8080"]
    }
  }
}

resource "google_compute_network_firewall_policy_rule" "rule2_gke_to_cloudsql" {
  project                 = var.project_id
  firewall_policy         = google_compute_network_firewall_policy.main.name
  rule_name               = "rule2-gke-to-cloudsql"
  priority                = 1010
  direction               = "EGRESS"
  action                  = "allow"
  enable_logging          = true
  target_service_accounts = [var.gke_node_sa_email]

  match {
    dest_ip_ranges = [local.psa_cidr]
    layer4_configs {
      ip_protocol = "tcp"
      ports       = ["3307"]
    }
  }
}

resource "google_compute_network_firewall_policy_rule" "rule3a_gke_to_googleapis" {
  project                 = var.project_id
  firewall_policy         = google_compute_network_firewall_policy.main.name
  rule_name               = "rule3-gke-to-google-apis"
  priority                = 1020
  direction               = "EGRESS"
  action                  = "allow"
  enable_logging          = true
  target_service_accounts = [var.gke_node_sa_email]

  match {
    dest_ip_ranges = [local.private_google]
    layer4_configs {
      ip_protocol = "tcp"
      ports       = ["443"]
    }
  }
}

resource "google_compute_network_firewall_policy_rule" "rule3b_gke_infra_cluster" {
  project                 = var.project_id
  firewall_policy         = google_compute_network_firewall_policy.main.name
  rule_name               = "rule3b-gke-intra-cluster"
  priority                = 1025
  direction               = "EGRESS"
  action                  = "allow"
  enable_logging          = true
  target_service_accounts = [var.gke_node_sa_email]

  match {
    dest_ip_ranges = [var.gke_subnet_cidr, var.gke_pods_cidr, var.gke_services_cidr, var.gke_master_cidr]
    layer4_configs {
      ip_protocol = "all"
    }
  }
}

resource "google_compute_network_firewall_policy_rule" "rule4_workplace_to_google_apis" {
  project         = var.project_id
  firewall_policy = google_compute_network_firewall_policy.main.name
  rule_name       = "rule4-workplace-to-google-apis"
  priority        = 1030
  direction       = "EGRESS"
  action          = "allow"
  enable_logging  = true

  target_secure_tags { name = google_tags_tag_value.quarantine.id }
  target_secure_tags { name = google_tags_tag_value.compliant.id }

  match {
    dest_ip_ranges = [local.private_google]
    layer4_configs {
      ip_protocol = "tcp"
      ports       = ["443"]
    }
  }
}

resource "google_compute_network_firewall_policy_rule" "rule5a_workplace_deny_internal" {
  project         = var.project_id
  firewall_policy = google_compute_network_firewall_policy.main.name
  rule_name       = "rule5a-workplace-deny-internal"
  priority        = 1035
  direction       = "EGRESS"
  action          = "deny"
  enable_logging  = true

  target_secure_tags { name = google_tags_tag_value.quarantine.id }
  target_secure_tags { name = google_tags_tag_value.compliant.id }

  match {
    dest_ip_ranges = ["10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16"]
    layer4_configs {
      ip_protocol = "all"
    }
  }
}


resource "google_compute_network_firewall_policy_rule" "rule5_compliant_to_internet" {
  project         = var.project_id
  firewall_policy = google_compute_network_firewall_policy.main.name
  rule_name       = "rule5-compliant-to-internet"
  priority        = 1040
  direction       = "EGRESS"
  action          = "allow"
  enable_logging  = true

  target_secure_tags { name = google_tags_tag_value.compliant.id }

  match {
    dest_ip_ranges = ["0.0.0.0/0"]
    layer4_configs {
      ip_protocol = "tcp"
      ports       = ["80", "443"] # 80 for apt mirrors; packages are signature-checked
    }
    layer4_configs {
      ip_protocol = "udp" # Chrome Remote Desktop media
    }
  }
}


resource "google_compute_network_firewall_policy_rule" "rule6_iap_ssh_to_workplace" {
  project         = var.project_id
  firewall_policy = google_compute_network_firewall_policy.main.name
  rule_name       = "rule6-iap-ssh-to-workplace"
  priority        = 1050
  direction       = "INGRESS"
  action          = "allow"
  enable_logging  = true

  target_secure_tags { name = google_tags_tag_value.quarantine.id }
  target_secure_tags { name = google_tags_tag_value.compliant.id }

  match {
    src_ip_ranges = ["35.235.240.0/20"]
    layer4_configs {
      ip_protocol = "tcp"
      ports       = ["22"]
    }
  }
}


resource "google_compute_network_firewall_policy_rule" "rule7_quarantine_to_repos" {
  project         = var.project_id
  firewall_policy = google_compute_network_firewall_policy.main.name
  rule_name       = "rule7-quarantine-to-repos"
  priority        = 1060
  direction       = "EGRESS"
  action          = "allow"
  enable_logging  = true

  target_secure_tags { name = google_tags_tag_value.quarantine.id }

  match {
    dest_fqdns = [
      "deb.debian.org",
      "security.debian.org",
      "packages.cloud.google.com",
      "dl.google.com",
    ]
    layer4_configs {
      ip_protocol = "tcp"
      ports       = ["80", "443"]
    }
  }
}

////default deny
resource "google_compute_network_firewall_policy_rule" "deny_all_egress" {
  project         = var.project_id
  firewall_policy = google_compute_network_firewall_policy.main.name
  rule_name       = "deny-all-egress"
  priority        = 65000
  direction       = "EGRESS"
  action          = "deny"
  enable_logging  = true

  match {
    dest_ip_ranges = ["0.0.0.0/0"]
    layer4_configs {
      ip_protocol = "all"
    }
  }
}

resource "google_compute_network_firewall_policy_rule" "deny_all_ingress" {
  project         = var.project_id
  firewall_policy = google_compute_network_firewall_policy.main.name
  rule_name       = "deny-all-ingress"
  priority        = 65001
  direction       = "INGRESS"
  action          = "deny"
  enable_logging  = true

  match {
    src_ip_ranges = ["0.0.0.0/0"]
    layer4_configs {
      ip_protocol = "all"
    }
  }
}