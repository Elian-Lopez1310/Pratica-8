FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

# Instala SSH, sudo y Python3
RUN apt-get update && \
    apt-get install -y --no-install-recommends openssh-server sudo python3 python3-apt ca-certificates && \
    rm -rf /var/lib/apt/lists/* && \
    mkdir -p /var/run/sshd

# Crea usuario ansible con password y privilegios sudo sin password
RUN useradd -m -s /bin/bash ansible && \
    echo "ansible:ansible" | chpasswd && \
    usermod -aG sudo ansible && \
    printf 'ansible ALL=(ALL) NOPASSWD:ALL\n' >/etc/sudoers.d/ansible

# Configura SSH para aceptar contraseña
RUN sed -i 's/^#\?PasswordAuthentication .*/PasswordAuthentication yes/' /etc/ssh/sshd_config && \
    sed -i 's/^#\?PermitRootLogin .*/PermitRootLogin yes/' /etc/ssh/sshd_config && \
    echo "AcceptEnv LANG LC_*" >> /etc/ssh/sshd_config

EXPOSE 22

CMD ["/usr/sbin/sshd", "-D", "-e"]
