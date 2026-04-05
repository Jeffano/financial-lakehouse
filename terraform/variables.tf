variable "project_id" {
  description = "Your GCP project ID"
  type        = string
}
 
variable "region" {
  description = "GCP region for all resources"
  type        = string
  default     = "us-central1"
}
 
variable "environment" {
  description = "Deployment environment: dev, stg, or prod"
  type        = string
  default     = "dev"
}