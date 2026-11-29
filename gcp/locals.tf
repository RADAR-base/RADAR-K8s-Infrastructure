locals {
    project_id = "foo"
    project_number = "12345"
    name = "bar"
    location = "europe-west1"
    region = local.location
    environment = "dev"

    labels = {
        environment = local.environment
        team = "baz"
    }
}