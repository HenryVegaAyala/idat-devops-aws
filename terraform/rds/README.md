# MySQL RDS Free Tier - Terraform

Este módulo de Terraform despliega una instancia MySQL RDS en la capa gratuita de AWS.

## Características

- ✅ MySQL 8.0 en AWS RDS
- ✅ Instancia `db.t3.micro` (Free Tier eligible)
- ✅ 20 GB de almacenamiento SSD (gp2)
- ✅ VPC dedicada con subredes públicas
- ✅ Security Group configurable
- ✅ Backups automáticos (7 días de retención)

## Requisitos Previos

- [Terraform](https://www.terraform.io/downloads.html) >= 1.0
- [AWS CLI](https://aws.amazon.com/cli/) configurado con credenciales válidas
- Cuenta AWS con Free Tier disponible

## Límites de Free Tier

La capa gratuita de AWS incluye:
- 750 horas de instancia `db.t3.micro` por mes (durante 12 meses)
- 20 GB de almacenamiento de base de datos
- 20 GB de almacenamiento de backup

## Uso

### 1. Configurar credenciales AWS

```bash
aws configure
```

### 2. Crear archivo de variables

```bash
cp terraform.tfvars.example terraform.tfvars
```

Editar `terraform.tfvars` con tus valores:

```hcl
aws_region   = "us-east-1"
project_name = "mi-proyecto"
db_name      = "mydb"
db_username  = "admin"
db_password  = "MiContraseñaSegura123!"
```

### 3. Inicializar Terraform

```bash
terraform init
```

### 4. Planificar cambios

```bash
terraform plan
```

### 5. Aplicar cambios

```bash
terraform apply
```

### 6. Obtener información de conexión

```bash
terraform output rds_endpoint
terraform output rds_hostname
```

## Conexión a la base de datos

### Usando MySQL Client

```bash
mysql -h <rds_hostname> -P 3306 -u admin -p mydb
```

### Usando Python

```python
import mysql.connector

connection = mysql.connector.connect(
    host="<rds_hostname>",
    port=3306,
    user="admin",
    password="<tu_password>",
    database="mydb"
)
```

## Estructura de Archivos

```
rds/
├── main.tf                  # Recursos principales (VPC, RDS, etc.)
├── variables.tf             # Definición de variables
├── outputs.tf               # Outputs del módulo
├── terraform.tfvars.example # Ejemplo de variables
├── .gitignore              # Archivos ignorados por Git
└── README.md               # Esta documentación
```

## Seguridad

⚠️ **Importante para producción:**

1. Cambiar `allowed_cidr_blocks` a tu IP específica en lugar de `0.0.0.0/0`
2. Usar AWS Secrets Manager para las credenciales
3. Considerar subredes privadas en lugar de públicas
4. Habilitar encryption at rest
5. Configurar `deletion_protection = true`

## Destruir infraestructura

```bash
terraform destroy
```

## Variables

| Variable | Descripción | Default |
|----------|-------------|---------|
| `aws_region` | Región de AWS | `us-east-1` |
| `project_name` | Nombre del proyecto | `idat-mysql` |
| `db_name` | Nombre de la BD | `mydb` |
| `db_username` | Usuario admin | `admin` |
| `db_password` | Contraseña | - |
| `mysql_version` | Versión MySQL | `8.0` |

## Outputs

| Output | Descripción |
|--------|-------------|
| `rds_endpoint` | Endpoint completo (host:port) |
| `rds_hostname` | Solo el hostname |
| `rds_port` | Puerto (3306) |
| `connection_string` | Comando de conexión MySQL |

## Costos

Esta configuración está diseñada para mantenerse dentro de la capa gratuita de AWS. Sin embargo, ten en cuenta:

- La capa gratuita es válida solo durante los primeros 12 meses
- Si excedes las 750 horas mensuales, se aplicarán cargos
- El tráfico de datos puede generar costos adicionales

## Licencia

MIT

