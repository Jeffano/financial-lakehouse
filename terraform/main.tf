terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}
 
provider "google" {
  project = var.project_id
  region  = var.region
}
 
# ── BRONZE BUCKET ─────────────────────────────────────────────────────────
resource "google_storage_bucket" "bronze" {
  name          = "${var.project_id}-bronze-${var.environment}"
  location      = var.region
  force_destroy = true   # Allows terraform destroy to delete non-empty bucket
 
  # Automatically delete objects older than 90 days to save costs
  lifecycle_rule {
    condition { age = 90 }
    action    { type = "Delete" }
  }
 
  # Versioning lets you recover accidentally overwritten files
  versioning { enabled = true }
}
 
# ── SILVER BUCKET ─────────────────────────────────────────────────────────
# Cleaned, validated Parquet Delta tables live here.
resource "google_storage_bucket" "silver" {
  name          = "${var.project_id}-silver-${var.environment}"
  location      = var.region
  force_destroy = true
  versioning    { enabled = true }
}
 
# ── GOLD BUCKET ───────────────────────────────────────────────────────────
# Business-ready aggregates. This is what analysts and dashboards query.
resource "google_storage_bucket" "gold" {
  name          = "${var.project_id}-gold-${var.environment}"
  location      = var.region
  force_destroy = true
  versioning    { enabled = true }
}
 
# ── AUDIT BUCKET ──────────────────────────────────────────────────────────
# Stores pipeline run logs for observability.
resource "google_storage_bucket" "audit" {
  name          = "${var.project_id}-audit-${var.environment}"
  location      = var.region
  force_destroy = true
}
 
# ── SERVICE ACCOUNT ───────────────────────────────────────────────────────
resource "google_service_account" "pipeline_sa" {
  account_id   = "pipeline-sa-${var.environment}"
  display_name = "Financial Lakehouse Pipeline Service Account"
}
 
# Give the service account read/write access to all buckets
resource "google_project_iam_member" "sa_storage_admin" {
  project = var.project_id
  role    = "roles/storage.objectAdmin"
  member  = "serviceAccount:${google_service_account.pipeline_sa.email}"
}