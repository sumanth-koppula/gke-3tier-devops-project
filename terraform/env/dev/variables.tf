variable "project_id"   { type = string }
variable "region"       { 
    type = string
     default = "us-central1"
      }
variable "cluster_name" { 
    type = string
     default = "p2-gke-cluster" 
     
     }
variable "zone" {
     type = string
      default = "us-central1-a" 
      }
