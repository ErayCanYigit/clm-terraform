# Inputs for the request form. A contains([...]) list becomes a drop-down list in CLM.

variable "name_prefix" {
  description = "Topic name prefix"
  type        = string
  default     = "clm-topic"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,29}[a-z0-9]$", var.name_prefix))
    error_message = "Use 3-31 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "retention_days" {
  description = "Message retention in days: 1, 3 or 7"
  type        = number
  default     = 7

  validation {
    condition     = contains([1, 3, 7], var.retention_days)
    error_message = "Choose 1, 3 or 7."
  }
}

variable "ack_deadline_seconds" {
  description = "Subscription acknowledgement deadline in seconds: 10, 30, 60 or 600"
  type        = number
  default     = 30

  validation {
    condition     = contains([10, 30, 60, 600], var.ack_deadline_seconds)
    error_message = "Choose 10, 30, 60 or 600."
  }
}

variable "message_ordering" {
  description = "Message ordering on the subscription: yes or no"
  type        = string
  default     = "no"

  validation {
    condition     = contains(["yes", "no"], var.message_ordering)
    error_message = "Choose yes or no."
  }
}
