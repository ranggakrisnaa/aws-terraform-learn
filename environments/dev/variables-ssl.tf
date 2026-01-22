variable "domain_name" {
  description = "Domain name for the web server (optional)"
  type        = string
  default     = ""
}

variable "ssl_email" {
  description = "Email for SSL certificate notifications"
  type        = string
  default     = ""
}

variable "enable_ssl" {
  description = "Enable SSL certificate installation"
  type        = bool
  default     = false
}