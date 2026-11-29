locals {
    domain = "${local.name}.com."
    external_dns_ksa_member = "principal://iam.googleapis.com/projects/${local.project_number}/locations/global/workloadIdentityPools/${local.project_id}.svc.id.goog/subject/ns/external-dns/sa/external-dns"  
}

module "public-dns" {
  providers = {
    google = google
    google-beta = google-beta
  }
  source     = "github.com/GoogleCloudPlatform/cloud-foundation-fabric.git//modules/dns?ref=f706bc3b6166787df01402f73a96f1de57097477" # v60.0.0

  project_id = local.project_id
  description = "Public DNS zone for ${local.name}"
  name       = local.name

  zone_config = {
    description = "Public DNS zone for ${local.name}"
    domain = local.domain
  }

  labels = local.labels
}

# allow external-dns kubernetes service account to edit DNS records
# https://kubernetes-sigs.github.io/external-dns/v0.24.0/docs/tutorials/gke/
resource "google_project_iam_member" "external_dns" {
  provider = google

  project = local.project_id
  role    = "roles/dns.admin"
  member  = local.external_dns_ksa_member
}