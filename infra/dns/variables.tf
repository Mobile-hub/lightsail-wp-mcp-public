variable "manage_records" {
  description = "false: touch nothing in Route 53, only work out the records (output dns_records) for whoever owns the zone, such as another team or a repository that manages DNS centrally. Turning it off on a stack that holds records deletes them: take them out of the state first if they must stay."
  type        = bool
  default     = true
}

variable "aws_profile" {
  description = "AWS CLI profile of the account that holds the hosted zone (null: default chain)."
  type        = string
  default     = null
}

variable "assume_role_arn" {
  description = "Optional role to assume in the zone's account."
  type        = string
  default     = null
}

variable "zone_name" {
  description = "Public hosted zone, e.g. example.org."
  type        = string
}

variable "hosts" {
  description = "Names to point at the instance: the WordPress site (WP_HOST, its aliases) and the service (MCP_HOST), inside zone_name. Empty: only the other records (e.g. mail before a migration's DNS switch)."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for h in var.hosts : can(regex("^[a-z0-9.-]+$", h))])
    error_message = "Lower-case host names."
  }
}

variable "ipv4" {
  description = "IPv4 address for the A records (null: read from the instance stack's state)."
  type        = string
  default     = null
}

variable "ipv6" {
  description = "IPv6 address for the AAAA records (null: from the instance stack's state; empty string: no AAAA)."
  type        = string
  default     = null
}

variable "instance_state_path" {
  description = "Local state file of the instance stack, used when ipv4/ipv6 are not given."
  type        = string
  default     = "../instance/terraform.tfstate"
}

variable "records" {
  description = "Other records (MX, TXT, CNAME, ...). TXT values are given without the quotes. A name/type given here replaces the mail stack's."
  type = list(object({
    name   = string
    type   = string
    values = list(string)
    ttl    = optional(number)
  }))
  default = []

  validation {
    condition     = alltrue([for r in var.records : contains(["MX", "TXT", "CNAME", "CAA", "SRV"], r.type) && length(r.values) > 0])
    error_message = "Record types: MX, TXT, CNAME, CAA or SRV (A and AAAA come from hosts), with at least one value."
  }
}

variable "mail_state_path" {
  description = "Local state file of the mail stack (infra/mail), whose dns_records output is added. null: none."
  type        = string
  default     = null
}

variable "allow_overwrite" {
  description = "Take over records that already exist (e.g. created by hand) instead of failing."
  type        = bool
  default     = false
}

variable "ttl" {
  type    = number
  default = 300
}

variable "tags" {
  type    = map(string)
  default = { project = "lightsail-wp-mcp" }
}
