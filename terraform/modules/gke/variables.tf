variable "project_id"           { type = string }
variable "region"               { type = string }
variable "cluster_name"         { type = string }
variable "network_name"         { type = string }
variable "subnet_name"          { type = string }
variable "node_service_account" { type = string }
variable "environment"          { 
    type = string
    default = "dev"
  }
variable "machine_type"         { 
    type = string
     default = "e2-standard-2"
      }
variable "min_node_count"       { 
    type = number
     default = 1
      }
variable "max_node_count"       { 
    type = number
     default = 3 
     }
variable "zone" { 
    type = string
     default = "us-central1-a" 
     }
