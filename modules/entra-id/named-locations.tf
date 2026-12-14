resource "azuread_named_location" "trusted_ip" {
  for_each = var.trusted_ip_locations

  display_name = local.trusted_ip_location_names[each.key]

  ip {
    ip_ranges = each.value.ip_ranges
    trusted   = each.value.trusted
  }
}

resource "azuread_named_location" "allowed_country" {
  for_each = var.allowed_country_locations

  display_name = local.allowed_country_location_names[each.key]

  country {
    countries_and_regions                 = each.value.countries_and_regions
    country_lookup_method                 = each.value.country_lookup_method
    include_unknown_countries_and_regions = each.value.include_unknown_countries_and_regions
  }
}
