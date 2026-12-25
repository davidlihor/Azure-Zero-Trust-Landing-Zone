module "naming" {
  source  = "Azure/naming/azurerm"
  version = "~> 0.4"

  suffix        = [var.workload, var.environment, var.region_short, var.instance]
  unique-length = 4
}
