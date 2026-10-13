locals {
  ip_cidr_range  = "10.0.0.0/16"
  pods_cidr_range = "172.16.0.0/20"
  services_cidr_range = "192.168.0.0/24"

  subnet_name = "${local.name}-${local.environment}"
}

module "vpc" {
  providers = {
    google = google
    google-beta = google-beta
  }
  source     = "github.com/GoogleCloudPlatform/cloud-foundation-fabric.git//modules/net-vpc?ref=f706bc3b6166787df01402f73a96f1de57097477" # v60.0.0

  project_id = local.project_id
  name       = local.name
  subnets = [
    {
      ip_cidr_range = local.ip_cidr_range
      name          = local.subnet_name
      region        = local.region
      description   = "Subnet for ${local.subnet_name}"
    
      secondary_ip_ranges = {
        pods     = { ip_cidr_range = local.pods_cidr_range }
        services = { ip_cidr_range = local.services_cidr_range }
      }
    },
  ]

  service_connection_policies = {

    # NOTE(littakake): Pods running inside the VPC connects to
    # cloud sql through a PSC (Private Service Connect) endpoint.
    # To allow the PSC connection we must define a service connection policy for cloud sql.
    cloud-sql = {
      location      = local.region
      service_class = "google-cloud-sql"
      limit         = 150
      psc_config = {
        subnetworks = [
          "${local.region}/${local.subnet_name}"
        ]
        limit = 10
      }
    }
  }
}
