package terraform

deny[msg] {
  resource := input.resource_changes[_]
  resource.type == "azurerm_storage_account"
  resource.change.after.enable_https_traffic_only == false
  msg := sprintf("Storage account '%s' must enforce HTTPS traffic only.", [resource.address])
}

deny[msg] {
  resource := input.resource_changes[_]
  resource.type == "azurerm_network_security_rule"
  resource.change.after.destination_port_range == "22"
  resource.change.after.source_address_prefix == "*"
  msg := sprintf("NSG rule '%s' exposes SSH (port 22) to 0.0.0.0/0.", [resource.address])
}
