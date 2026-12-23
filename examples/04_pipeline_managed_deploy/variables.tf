variable "location" {
  description = "Azure region."
  type        = string
  default     = "westeurope"
}

variable "tags" {
  description = "Common tags."
  type        = map(string)
  default = {
    project = "foggykitchen"
    env     = "dev"
  }
}

variable "deployment_managed_by_pipeline" {
  description = "Set false only for a separate control deployment."
  type        = bool
  default     = true
}
