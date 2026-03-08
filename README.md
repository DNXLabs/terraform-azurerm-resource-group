# terraform-azure-resource-group

Terraform module for creating standalone Azure Resource Groups. Use this module when you need to provision a shared Resource Group that will be referenced (not owned) by other modules that use `resource_group.create = false`.

This is a lightweight utility module designed for shared infrastructure patterns where a single Resource Group hosts multiple resources from different modules.

## Features

- **Standalone Resource Group**: Create dedicated resource groups independent of other modules
- **Tagging Strategy**: Built-in default tagging with custom tag support
- **Simple Interface**: Minimal configuration with just name, location, and tags

## Usage

### Example 1

A shared resource group for multiple development resources.

```hcl
module "rg_dev" {
  source = "./modules/resourcegroup"

  name     = "rg-mycompany-dev-aue-shared-001"
  location = "australiaeast"

  tags = {
    project     = "shared-infrastructure"
    environment = "development"
  }
}

# Reference in other modules
module "storage" {
  source = "./modules/storage"

  resource_group = {
    create = false
    name   = module.rg_dev.name
  }
  # ...
}
```

### Example 2

Dedicated resource groups for DNS zones and network infrastructure.

```hcl
module "rg_dns" {
  source = "./modules/resourcegroup"

  name     = "rg-contoso-prod-aue-dns-001"
  location = "australiaeast"

  tags = {
    project     = "dns-infrastructure"
    environment = "production"
    stack       = "network"
  }
}

module "rg_network" {
  source = "./modules/resourcegroup"

  name     = "rg-contoso-prod-aue-network-001"
  location = "australiaeast"

  tags = {
    project     = "network-infrastructure"
    environment = "production"
    stack       = "network"
  }
}

# Reference in network module
module "network" {
  source = "./modules/network"

  resource_group = {
    create = false
    name   = module.rg_network.name
  }
  # ...
}
```

### Using YAML Variables

Create a `vars/network.yaml` file:

```yaml
resource_groups:
  network:
    name: rg-managed-services-lab-aue-network-001
    location: australiaeast
    tags:
      stack: network

  dns:
    name: rg-managed-services-lab-aue-dns-001
    location: australiaeast
    tags:
      stack: dns
```

Then use in your Terraform:

```hcl
locals {
  workspace = yamldecode(file("vars/${terraform.workspace}.yaml"))
}

module "resource_groups" {
  for_each = try(local.workspace.resource_groups, {})

  source = "./modules/resourcegroup"

  name     = each.value.name
  location = each.value.location
  tags     = try(each.value.tags, {})
}
```

## Outputs

| Name | Description |
|------|-------------|
| `id` | Resource Group ID |
| `name` | Resource Group name |
| `location` | Resource Group location |

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.6.0 |
| azurerm | >= 4.0.0 |

## Providers

| Name | Version |
|------|---------|
| azurerm | >= 4.0.0 |

## Inputs

| Name | Description | Type | Required |
|------|-------------|------|----------|
| `name` | Name of the Resource Group | string | yes |
| `location` | Azure region for the Resource Group | string | yes |
| `tags` | Extra tags merged with default tags | map(string) | no |

## License

Apache 2.0 Licensed. See LICENSE for full details.

## Authors

Module managed by DNX Solutions.

## Contributing

Please read CONTRIBUTING.md for details on our code of conduct and the process for submitting pull requests.
