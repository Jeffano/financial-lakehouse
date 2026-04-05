output "bronze_bucket" {
  value = google_storage_bucket.bronze.name
}
output "silver_bucket" {
  value = google_storage_bucket.silver.name
}
output "gold_bucket" {
  value = google_storage_bucket.gold.name
}
output "pipeline_sa_email" {
  value = google_service_account.pipeline_sa.email
}