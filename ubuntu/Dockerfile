FROM ubuntu:22.04

# Evitar prompts interactivos durante la instalación
ENV DEBIAN_FRONTEND=noninteractive

# Instalar OpenSSH Server, Java 17 y dependencias necesarias
RUN apt-get update && apt-get install -y \
    openssh-server \
    sudo \
    python3 \
    python3-pip \
    openjdk-17-jdk \
    && rm -rf /var/lib/apt/lists/*

# Crear directorio para SSH
RUN mkdir /var/run/sshd

# Crear usuario jenkins para conexión SSH
RUN useradd -m -s /bin/bash jenkins && \
    echo "jenkins:jenkins" | chpasswd && \
    usermod -aG sudo jenkins

# Permitir acceso SSH con contraseña (para pruebas iniciales)
RUN sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config && \
    sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin no/' /etc/ssh/sshd_config

# Crear directorio .ssh para el usuario jenkins
RUN mkdir -p /home/jenkins/.ssh && \
    chmod 700 /home/jenkins/.ssh && \
    chown jenkins:jenkins /home/jenkins/.ssh

# Crear directorio de trabajo para el agente Jenkins
RUN mkdir -p /home/jenkins/agent && \
    chown jenkins:jenkins /home/jenkins/agent

# Exponer puerto SSH
EXPOSE 22

# Iniciar servicio SSH
CMD ["/usr/sbin/sshd", "-D"]

