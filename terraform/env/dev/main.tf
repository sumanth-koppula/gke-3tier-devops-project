terraform {
  required_version = ">= 1.7"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }

  backend "gcs" {
    bucket = "p2-gke-3tier-dev-tf-state"
    prefix = "p2-gke-3tier/dev"
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

module "iam" {
  source     = "../../modules/iam"
  project_id = var.project_id
}

module "vpc" {
  source     = "../../modules/vpc"
  project_id = var.project_id
  region     = var.region
}

module "gke" {
  source               = "../../modules/gke"
  project_id           = var.project_id
  region               = var.region
  cluster_name         = var.cluster_name
  network_name         = module.vpc.network_name
  subnet_name          = module.vpc.subnet_name
  node_service_account = module.iam.node_service_account_email
  environment          = "dev"
  zone                 = var.zone
  machine_type         = "e2-standard-2"
  min_node_count       = 1
  max_node_count       = 3
}