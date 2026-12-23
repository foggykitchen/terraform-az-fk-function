"""Check the exact external-deployment ownership boundary without Azure access."""
from pathlib import Path
import re

text = (Path(__file__).resolve().parents[1] / "main.tf").read_text()
apps = dict(re.findall(r'^resource "azurerm_linux_function_app" "([^\"]+)" \{(.*?)(?=^resource |\Z)', text, re.M | re.S))
assert set(apps) == {"this", "pipeline"}
assert "ignore_changes" not in apps["this"], "Default mode must retain Terraform ownership."
block = re.search(r'ignore_changes\s*=\s*\[(.*?)\n\s*\]', apps["pipeline"], re.S)
assert block, "Pipeline mode needs explicit deployment-setting ownership."
entries = {entry.strip() for entry in block[1].split(",") if entry.strip()}
assert entries == {
    'app_settings["WEBSITE_RUN_FROM_PACKAGE"]',
    'app_settings["WEBSITE_ENABLE_SYNC_UPDATE_SITE"]',
}, "Ignore only the two deployment-owned keys; never the full app_settings map."
print("PASS: only package URL and sync-update flag are externally owned; default mode unchanged.")
