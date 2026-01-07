# Conexión SSH desde Jenkins a Ubuntu

## Configuración aplicada

Se ha configurado el contenedor Ubuntu con:
- OpenSSH Server instalado y corriendo en el puerto 22
- Usuario `jenkins` con contraseña `jenkins` (cambiar en producción)
- Python3 instalado (necesario para Ansible)

## Pasos para conectarse desde Jenkins

### 1. Levantar los contenedores
```bash
docker-compose up -d --build
```

### 2. Verificar que los contenedores estén corriendo
```bash
docker-compose ps
```

### 3. Conexión desde el host
```bash
ssh jenkins@localhost -p 2222
# Contraseña: jenkins
```

### 4. Conexión desde Jenkins (dentro de la red Docker)
Desde dentro del contenedor Jenkins, puedes conectarte usando:
```bash
ssh jenkins@ubuntu_server
# Contraseña: jenkins
```

### 5. Configurar credenciales en Jenkins UI

1. Ir a **Manage Jenkins** > **Manage Credentials**
2. Agregar nuevas credenciales:
   - **Kind**: SSH Username with password
   - **Username**: jenkins
   - **Password**: jenkins
   - **ID**: ubuntu-ssh-credentials

### 6. Configurar nodo agente SSH en Jenkins

1. Ir a **Manage Jenkins** > **Nodes** > **New Node**
2. Ingresar un nombre para el nodo (ej: `ubuntu-agent`)
3. Seleccionar **Permanent Agent** y hacer clic en **Create**
4. Configurar los siguientes campos:
   - **Remote root directory**: `/home/jenkins/agent` ⚠️ **IMPORTANTE**
   - **Labels**: `ubuntu docker` (opcional, para filtrar jobs)
   - **Usage**: Use this node as much as possible
   - **Launch method**: Launch agents via SSH
   - **Host**: `ubuntu_server`
   - **Credentials**: seleccionar las credenciales creadas en el paso anterior
   - **Host Key Verification Strategy**: Known hosts file Verification Strategy
5. En **Advanced** configurar:
   - **Port**: `22`
   - **JavaPath**: `/usr/bin/java` (si Java está instalado en el agente)
6. Guardar y hacer clic en **Launch agent**

### 7. Preparar el directorio de trabajo en el agente

Antes de lanzar el agente, asegúrate de que el directorio de trabajo exista:
```bash
docker exec ubuntu_server mkdir -p /home/jenkins/agent
docker exec ubuntu_server chown jenkins:jenkins /home/jenkins/agent
```

### 8. Instalar Java en el agente (requerido para Jenkins agent)

El agente SSH necesita Java para ejecutar `remoting.jar`:
```bash
docker exec ubuntu_server apt-get update
docker exec ubuntu_server apt-get install -y default-jdk
```

O añade esto al Dockerfile del contenedor Ubuntu:
```dockerfile
RUN apt-get update && apt-get install -y default-jdk
```

## Usando SSH con claves (Recomendado para producción)

### Generar clave SSH en Jenkins
```bash
docker exec -it jenkins_server bash
ssh-keygen -t rsa -b 4096 -C "jenkins@jenkins_server"
```

### Copiar la clave pública al servidor Ubuntu
```bash
docker exec jenkins_server cat /var/jenkins_home/.ssh/id_rsa.pub | \
docker exec -i ubuntu_server bash -c "cat >> /home/jenkins/.ssh/authorized_keys"

docker exec ubuntu_server chown jenkins:jenkins /home/jenkins/.ssh/authorized_keys
docker exec ubuntu_server chmod 600 /home/jenkins/.ssh/authorized_keys
```

### Probar conexión sin contraseña
```bash
docker exec -it jenkins_server ssh jenkins@ubuntu_server
```

## Notas de seguridad

⚠️ **Para producción:**
- Cambiar la contraseña del usuario jenkins
- Deshabilitar autenticación por contraseña y usar solo claves SSH
- Configurar fail2ban para protección contra ataques de fuerza bruta

