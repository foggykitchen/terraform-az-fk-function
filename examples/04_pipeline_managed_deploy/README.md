# Deploy Python code outside OpenTofu

This example creates a public Linux Y1 Function App with Python 3.12 and host storage. The Azure CLI plays the role of a pipeline. The anonymous HTTP trigger serves only a greeting. Azure DevOps is optional.

The example defaults to `deployment_managed_by_pipeline = true`. Leave `zip_deploy_file` unset. The lifecycle rule targets only `app_settings["WEBSITE_RUN_FROM_PACKAGE"]`. The control showed that ZIP deployment added this setting and OpenTofu planned to remove it. Treat that URL as sensitive. Other settings, including Key Vault references, remain under OpenTofu management.

## Compare two fresh deployments

Use an authenticated Azure CLI and configure AzureRM for the intended subscription. Run from this directory. Keep state, plans and CLI output private. Obtain approval separately for each live step. Resources can incur charges.

Start with the control. Keep the environment variable set through cleanup.

```sh
export TF_VAR_deployment_managed_by_pipeline=false
tofu init
tofu apply
```

Check the baseline. Require exit code 0 before deploying code.

```sh
tofu plan -detailed-exitcode
```

Build a ZIP with host.json at its root and deploy it independently.

```sh
(cd function && zip -q ../function.zip function_app.py host.json requirements.txt)
az functionapp deployment source config-zip \
  --resource-group "$(tofu output -raw resource_group_name)" \
  --name "$(tofu output -raw function_app_name)" \
  --src function.zip --only-show-errors --output none
```

Allow time for trigger discovery. Verify HTTP 200 and check for drift.

```sh
curl -sS -o /dev/null -w '%{http_code}\n' "$(tofu output -raw function_url)"
tofu plan -detailed-exitcode
```

Exit 1 indicates an error. For exit 2, record only changed attribute paths and actions. Never publish package URLs or setting values. Clean up after approval.

```sh
tofu destroy
unset TF_VAR_deployment_managed_by_pipeline
```

If the control returned 0 after deployment, stop and reassess the need for this mode. If it showed deployment drift, repeat with the example default in clean state. Both plans must exit 0. Switching modes on an existing app changes its resource address and can cause replacement.

## Verification on 2026-12-22

- STATIC — OpenTofu 1.11.6 and AzureRM 4.81.0. The module and example validated, all three mocked plans passed, and the ZIP passed its integrity check. Initial sandbox validation could not start provider plugins. The first mock generated an invalid service plan ID. The second generated a value for the omitted computed ZIP path. The corrected tests use a sentinel plan ID and check the ZIP input and rejection precondition.
- DEPLOYED — Control apply (deployment_managed_by_pipeline = false) succeeded in West Europe in 3m40s. OpenTofu added five resources including the random suffix, changed zero and destroyed zero. Before ZIP deployment, the control `tofu plan -detailed-exitcode` returned 0 (no changes). After ZIP deployment and HTTP verification, the same control plan returned 2. OpenTofu proposed one in-place update to `azurerm_linux_function_app.this[0]` (0 additions, 0 deletions). The only proposed change was removal of `app_settings["WEBSITE_RUN_FROM_PACKAGE"]` (value redacted). The plan was never applied. Control cleanup succeeded with five resources destroyed. No managed instances remained in state and Azure confirmed the resource group was gone.
- RUNTIME — Control ZIP deployment via `az functionapp deployment source config-zip` returned exit code 0 in 19 seconds. After deployment, `GET /api/hello` returned HTTP 200 with the exact body `Hello, FoggyKitchen!`.

The default resource body matches v0.1.0 byte for byte after removing the new count line. The moved block maps the former singleton to `azurerm_linux_function_app.this[0]`. The default mock selects that instance and preserves ZIP configuration. With unchanged inputs, provider and remote state, the move should produce zero infrastructure changes. A plan-only mock cannot load prior state to prove a live upgrade.

## Pipeline verification on 2026-12-23

- DEPLOYED — OpenTofu 1.11.6 with AzureRM 4.81.0 created the pipeline variant in West Europe in 3m30s. Five resources were added, none changed or destroyed. State confirms `azurerm_linux_function_app.pipeline[0]`. Before ZIP deployment, `tofu plan -detailed-exitcode` returned 0 (no changes) with `deployment_managed_by_pipeline = true`.
- RUNTIME — External ZIP deployment via `az functionapp deployment source config-zip` returned exit code 0 in 16 seconds. After deployment, `GET /api/hello` returned HTTP 200 with the exact body `Hello, FoggyKitchen!`. After the HTTP check, `tofu plan -detailed-exitcode` returned 0 (no changes). The control returned 2 and proposed removing `WEBSITE_RUN_FROM_PACKAGE`. Ignoring that key alone prevented the removal in this test.
- CLEANUP — OpenTofu destroyed all five resources. No managed instances remained in state. Azure confirmed the resource group was gone.
