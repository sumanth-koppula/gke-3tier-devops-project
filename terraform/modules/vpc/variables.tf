variable "project_id"    { type = string }
variable "region"        { type = string }
variable "subnet_cidr"   { 
    type = string 
    default = "10.10.0.0/24" 
}
variable "pods_cidr"     {
     type = string
      default = "10.20.0.0/16" 
      }
variable "services_cidr" {
     type = string
      default = "10.30.0.0/20"
       }