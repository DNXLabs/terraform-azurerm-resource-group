variable "name" {
  description = "Name of the Resource Group."
  type        = string
}

variable "location" {
  description = "Azure region for the Resource Group."
  type        = string
}

variable "tags" {
  description = "Extra tags merged with default tags."
  type        = map(string)
  default     = {}
}
