# Variables para la configuración de MySQL RDS

variable "aws_region" {
  description = "AWS region para desplegar los recursos"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Nombre del proyecto para etiquetar recursos"
  type        = string
  default     = "idat-mysql"
}

variable "environment" {
  description = "Ambiente de despliegue"
  type        = string
  default     = "development"
}

# VPC Configuration
variable "vpc_cidr" {
  description = "CIDR block para la VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_1_cidr" {
  description = "CIDR block para la subred pública 1"
  type        = string
  default     = "10.0.1.0/24"
}

variable "public_subnet_2_cidr" {
  description = "CIDR block para la subred pública 2"
  type        = string
  default     = "10.0.2.0/24"
}

# Database Configuration
variable "db_name" {
  description = "Nombre de la base de datos inicial"
  type        = string
  default     = "mydb"
}

variable "db_username" {
  description = "Usuario administrador de la base de datos"
  type        = string
  default     = "admin"
  sensitive   = true
}

variable "db_password" {
  description = "Contraseña del usuario administrador"
  type        = string
  default     = "AKIA6IMWNZ67OEPNDNW5"
  sensitive   = true
}

variable "mysql_version" {
  description = "Versión de MySQL"
  type        = string
  default     = "8.0"
}

# Security Configuration
variable "allowed_cidr_blocks" {
  description = "Lista de CIDR blocks permitidos para conectarse a MySQL"
  type        = list(string)
  default     = ["0.0.0.0/0"] # Cambiar en producción
}

