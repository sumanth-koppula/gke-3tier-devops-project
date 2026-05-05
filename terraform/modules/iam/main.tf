resource "google_service_account" "gke_nodes" {
  account_id   = "${var.project_id}-gke-sa"
  display_name = "GKE Node Service Account"
  project      = var.project_id
}

locals {
  node_roles = [
    "roles/logging.logWriter",
    "roles/monitoring.metricWriter",
    "roles/monitoring.viewer",
    "roles/artifactregistry.reader",
  ]
}

resource "google_project_iam_member" "node_roles" {
  for_each = toset(local.node_roles)
  project  = var.project_id
  role     = each.value
  member   = "serviceAccount:${google_service_account.gke_nodes.email}"
}