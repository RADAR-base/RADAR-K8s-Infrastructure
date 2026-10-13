module "cluster" {
  providers = {
    google = google
    google-beta = google-beta
  }
  source     = "github.com/GoogleCloudPlatform/cloud-foundation-fabric.git//modules/gke-cluster-autopilot?ref=f706bc3b6166787df01402f73a96f1de57097477" # v60.0.0

  project_id = local.project_id
  name       = local.name
  location   = local.location
  release_channel = "REGULAR"

  deletion_protection = false

  access_config = {
    private_nodes = false
    ip_access = {
      gcp_public_cidrs_access_enabled = true
      authorized_ranges = {
        internal-vms = "10.0.0.0/8"
      }
    }
  }

  vpc_config = {
    network    = module.vpc.network.self_link
    subnetwork = module.vpc.subnets["${local.region}/${local.name}-${local.environment}"].self_link
    secondary_range_names = {
      pods     = "pods"
      services = "services"
    }
  }

  enable_features = {
    anonymous_authentication = "LIMITED"
  }

  logging_config = {
    enable_api_server_logs         = true
    enable_scheduler_logs          = true
    enable_controller_manager_logs = true
  }

  monitoring_config = {
    enable_api_server_metrics         = true
    enable_controller_manager_metrics = true
    enable_scheduler_metrics          = true

    enable_cadvisor_metrics    = true
    enable_daemonset_metrics   = true
    enable_deployment_metrics  = true
    enable_hpa_metrics         = true
    enable_pod_metrics         = true
    enable_statefulset_metrics = true
    enable_storage_metrics     = true
  }
  
  labels = local.labels
}
