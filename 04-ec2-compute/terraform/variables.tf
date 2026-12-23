variable "ami_id" {
  description = "AMI ID supplied for infrastructure testing"
  type        = string

  validation {
    condition     = can(regex("^ami-[0-9a-f]{17}$", var.ami_id))
    error_message = "Provide a valid AMI ID format."
  }
}
