module "naming" {
  source  = "Azure/naming/azurerm"
  version = "~> 0.4"

  suffix        = [var.workload, var.environment, var.region_short, var.instance]
  unique-length = 4
}

module "subnet_naming" {
  source   = "Azure/naming/azurerm"
  version  = "~> 0.4"
  for_each = var.subnets

  suffix = [each.key, var.workload, var.environment, var.region_short, var.instance]
}
