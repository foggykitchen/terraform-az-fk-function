output "id" {
  description = "Linux Function App resource ID."
  value       = local.function_app.id
}

output "name" {
  description = "Linux Function App name."
  value       = local.function_app.name
}

output "service_plan_id" {
  description = "Effective Service Plan resource ID."
  value       = local.effective_service_plan_id
}

output "service_plan_name" {
  description = "Created Service Plan name, or null when attaching to an existing plan."
  value       = local.effective_service_plan_name
}

output "default_hostname" {
  description = "Default Function App hostname."
  value       = local.function_app.default_hostname
}

output "principal_id" {
  description = "System-assigned identity principal ID, when present."
  value       = try(local.function_app.identity[0].principal_id, null)
}

output "identity" {
  description = "Function App managed identity attributes."
  value       = local.function_app.identity
}

output "outbound_ip_address_list" {
  description = "Current outbound IP addresses."
  value       = local.function_app.outbound_ip_address_list
}

output "possible_outbound_ip_address_list" {
  description = "Possible outbound IP addresses."
  value       = local.function_app.possible_outbound_ip_address_list
}
