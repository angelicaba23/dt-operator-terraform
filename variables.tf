variable "kubeconfig_path" {
  description = "Ruta al archivo kubeconfig"
  type        = string
  default     = "~/.kube/config"
}

variable "kube_context" {
  description = "Contexto de kubectl a usar"
  type        = string
  default     = ""
}

# CSI Driver - Server
variable "csidriver_server_cpu_request" {
  description = "CPU request para csidriver.server"
  type        = string
  default     = "40m"
}

variable "csidriver_server_cpu_limit" {
  description = "CPU limit para csidriver.server"
  type        = string
  default     = "40m"
}

# CSI Driver - Provisioner
variable "csidriver_provisioner_cpu_request" {
  description = "CPU request para csidriver.provisioner"
  type        = string
  default     = "50m"
}

variable "csidriver_provisioner_cpu_limit" {
  description = "CPU limit para csidriver.provisioner"
  type        = string
  default     = "50m"
}