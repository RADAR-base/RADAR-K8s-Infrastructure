module "db" {
  providers = {
    google = google
    google-beta = google-beta
  }
  source     = "github.com/GoogleCloudPlatform/cloud-foundation-fabric.git//modules/cloudsql-instance?ref=f706bc3b6166787df01402f73a96f1de57097477" # v60.0.0

  project_id = local.project_id
  name                          = local.name
  region                        = local.region
  database_version              = "POSTGRES_15"
  tier                          = "db-f1-micro"
  data_api_access               = "ALLOW_DATA_API"

  network_config = {
    connectivity = {
      psc_config = {
        allowed_consumer_projects = [local.project_id]
        psc_auto_dns_enabled      = true
        psc_auto_connections = [{
          consumer_network            = "projects/${local.project_id}/global/networks/${module.vpc.name}"
          consumer_service_project_id = local.project_id
        }]
      }
    }
  }

  gcp_deletion_protection       = false
  terraform_deletion_protection = false
}