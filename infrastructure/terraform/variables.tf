variable "subscription_id" {
  type        = string
  description = "Explicit subscription. No credentials are stored here."
}

variable "enable_cloud" {
  type        = bool
  default     = false
  description = "Keep false until cost exposure has been explicitly approved."
}

variable "cost_risk_accepted" {
  type        = bool
  default     = false
  description = "Human approval of uncertain billing and free-tier eligibility; not a zero-cost guarantee."
}

variable "prefix" {
  type    = string
  default = "devknowledge"
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{2,18}$", var.prefix))
    error_message = "Use 3–19 lowercase letters, digits or hyphens, starting with a letter."
  }
}

variable "location" {
  type    = string
  default = "westeurope"
}

variable "environments" {
  description = "API configuration for dev and prod. Both are required when cloud resources are enabled."
  type = map(object({
    issuer          = string
    audience        = string
    admin_subject   = string
    frontend_origin = string
    image           = string
  }))
  default = {}

  validation {
    condition     = alltrue([for name in keys(var.environments) : contains(["dev", "prod"], name)])
    error_message = "Only dev and prod are valid environment names."
  }

  validation {
    condition     = alltrue([for env in var.environments : startswith(env.issuer, "https://")])
    error_message = "Each issuer must use HTTPS."
  }

  validation {
    condition     = alltrue([for env in var.environments : trimspace(env.audience) != ""])
    error_message = "Each API audience must be non-empty."
  }

  validation {
    condition     = alltrue([for env in var.environments : startswith(env.frontend_origin, "https://")])
    error_message = "Each frontend origin must use HTTPS."
  }

  validation {
    condition = alltrue([
      for env in var.environments :
      startswith(env.admin_subject, "${env.issuer}|") && trimspace(trimprefix(env.admin_subject, "${env.issuer}|")) != ""
    ])
    error_message = "Use the exact issuer followed by | and the verified admin subject."
  }

  validation {
    condition     = alltrue([for env in var.environments : can(regex("^\\S+@sha256:[a-f0-9]{64}$", env.image))])
    error_message = "Pin each image to a SHA-256 digest using repository@sha256:<64 lowercase hex characters>."
  }
}
