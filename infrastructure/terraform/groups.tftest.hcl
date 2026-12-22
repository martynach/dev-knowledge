# Run with terraform test -var-file=terraform.example.tfvars
mock_provider "azurerm" {
  override_resource {
    target          = azurerm_user_assigned_identity.api["dev"]
    override_during = plan
    values = {
      id           = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/dkexample-dev-rg/providers/Microsoft.ManagedIdentity/userAssignedIdentities/dkexample-dev-api"
      principal_id = "00000000-0000-0000-0000-000000000001"
    }
  }

  override_resource {
    target          = azurerm_user_assigned_identity.api["prod"]
    override_during = plan
    values = {
      id           = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/dkexample-prod-rg/providers/Microsoft.ManagedIdentity/userAssignedIdentities/dkexample-prod-api"
      principal_id = "00000000-0000-0000-0000-000000000002"
    }
  }

  override_resource {
    target          = azurerm_cosmosdb_account.shared[0]
    override_during = plan
    values          = { id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/dkexample-shared-rg/providers/Microsoft.DocumentDB/databaseAccounts/dkexample-cosmos" }
  }
}

run "disabled" {
  command = plan

  assert {
    condition = (
      length(azurerm_resource_group.environment) == 0 &&
      length(azurerm_resource_group.shared) == 0 &&
      length(azurerm_cosmosdb_account.shared) == 0 &&
      length(azurerm_container_app_environment.shared) == 0 &&
      length(output.api_origins) == 0 && length(output.frontend_origins) == 0
    )
    error_message = "The example must leave cloud resources disabled."
  }
}

run "approval_required" {
  command = plan
  variables {
    enable_cloud = true
  }
  expect_failures = [terraform_data.cost_gate]
}

run "enabled" {
  command = plan
  variables {
    enable_cloud       = true
    cost_risk_accepted = true
  }

  assert {
    condition = (
      azurerm_resource_group.shared[0].name == "${var.prefix}-shared-rg" &&
      azurerm_cosmosdb_account.shared[0].resource_group_name == "${var.prefix}-shared-rg" &&
      azurerm_container_app_environment.shared[0].resource_group_name == "${var.prefix}-shared-rg"
    )
    error_message = "Cosmos and the Container Apps environment must share a group."
  }

  assert {
    condition = alltrue([
      for key in ["dev", "prod"] :
      azurerm_resource_group.environment[key].name == "${var.prefix}-${key}-rg" &&
      azurerm_container_app.api[key].resource_group_name == "${var.prefix}-${key}-rg" &&
      azurerm_user_assigned_identity.api[key].resource_group_name == "${var.prefix}-${key}-rg" &&
      azurerm_static_web_app.frontend[key].resource_group_name == "${var.prefix}-${key}-rg" &&
      azurerm_cosmosdb_sql_database.environment[key].resource_group_name == "${var.prefix}-shared-rg" &&
      azurerm_cosmosdb_sql_container.content[key].resource_group_name == "${var.prefix}-shared-rg" &&
      azurerm_cosmosdb_sql_container.content[key].database_name == "devknowledge-${key}" &&
      azurerm_cosmosdb_sql_role_assignment.api[key].resource_group_name == "${var.prefix}-shared-rg" &&
      azurerm_cosmosdb_sql_role_assignment.api[key].principal_id == azurerm_user_assigned_identity.api[key].principal_id &&
      azurerm_cosmosdb_sql_role_assignment.api[key].scope == "${azurerm_cosmosdb_account.shared[0].id}/dbs/devknowledge-${key}"
    ])
    error_message = "Check app groups, database placement and per-identity database scopes."
  }
}
