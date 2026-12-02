module "network" {
  source     = "./Network"
  project_id = var.project_id
  region     = var.region
  gke_node_sa_email = "gke-nodes@${var.project_id}.iam.gserviceaccount.com"
}