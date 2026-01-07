# Outputs de la infraestructura MySQL RDS

output "rds_endpoint" {
  description = "Endpoint de conexión de la instancia RDS MySQL"
  value       = aws_db_instance.mysql.endpoint
}

output "rds_hostname" {
  description = "Hostname de la instancia RDS MySQL"
  value       = aws_db_instance.mysql.address
}

output "rds_port" {
  description = "Puerto de la instancia RDS MySQL"
  value       = aws_db_instance.mysql.port
}

output "rds_database_name" {
  description = "Nombre de la base de datos"
  value       = aws_db_instance.mysql.db_name
}

output "rds_username" {
  description = "Usuario administrador de la base de datos"
  value       = aws_db_instance.mysql.username
  sensitive   = true
}

output "vpc_id" {
  description = "ID de la VPC"
  value       = aws_vpc.main.id
}

output "security_group_id" {
  description = "ID del Security Group de RDS"
  value       = aws_security_group.rds.id
}

output "connection_string" {
  description = "Cadena de conexión MySQL"
  value       = "mysql -h ${aws_db_instance.mysql.address} -P ${aws_db_instance.mysql.port} -u ${aws_db_instance.mysql.username} -p ${aws_db_instance.mysql.db_name}"
  sensitive   = true
}

