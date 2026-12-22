# Fictional values only. Replace all placeholders before any approved deployment.
subscription_id    = "00000000-0000-0000-0000-000000000000"
prefix             = "dkexample"
location           = "westeurope"
enable_cloud       = false
cost_risk_accepted = false

# Use the exact token issuer and verified subject in issuer|subject format.
environments = {
  dev = {
    issuer          = "https://login.example.com/dev/v2.0"
    audience        = "example-dev-api"
    admin_subject   = "https://login.example.com/dev/v2.0|example-dev-subject"
    frontend_origin = "https://dev.example.com"
    image           = "registry.example.com/devknowledge/api@sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
  }

  prod = {
    issuer          = "https://login.example.com/prod/v2.0"
    audience        = "example-prod-api"
    admin_subject   = "https://login.example.com/prod/v2.0|example-prod-subject"
    frontend_origin = "https://prod.example.com"
    image           = "registry.example.com/devknowledge/api@sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
  }
}
