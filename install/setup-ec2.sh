#!/bin/bash
# ============================================================
# setup-ec2.sh — Executa dentro da EC2 (Ubuntu 24.04)
# Instala Docker, sobe RabbitMQ e baixa o JAR do chat.
#
# Uso:
#   bash setup-ec2.sh
# ============================================================

set -e

echo "==> [1/4] Atualizando sistema..."
sudo apt update && sudo apt upgrade -y

echo "==> [2/4] Instalando Docker..."
sudo apt install -y ca-certificates curl gnupg lsb-release
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | \
  sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
  https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin
sudo usermod -aG docker $USER

echo "==> [3/4] Subindo RabbitMQ 4..."
mkdir -p ~/rabbitmq/data ~/rabbitmq/log

cat > ~/rabbitmq/docker-compose.yml << 'EOF'
services:
  rabbitmq:
    image: rabbitmq:4-management
    container_name: rabbitmq
    restart: unless-stopped
    hostname: rabbitmq1
    ports:
      - "5672:5672"
      - "15672:15672"
      - "4369:4369"
      - "25672:25672"
    environment:
      RABBITMQ_DEFAULT_USER: admin
      RABBITMQ_DEFAULT_PASS: password
      RABBITMQ_NODENAME: rabbit@rabbitmq1
      RABBITMQ_ERLANG_COOKIE: "CLUSTER_SECRET_TOKEN"
    volumes:
      - ./data:/var/lib/rabbitmq
      - ./log:/var/log/rabbitmq
    networks:
      - rabbitmq_net
networks:
  rabbitmq_net:
    driver: bridge
EOF

sudo docker compose -f ~/rabbitmq/docker-compose.yml up -d

echo "==> [4/4] Instalando Java 17..."
sudo apt install -y openjdk-17-jre-headless

echo ""
echo "================================================================"
echo "  Setup concluido!"
echo "  RabbitMQ management: http://$(curl -s ifconfig.me):15672"
echo "  Usuario: admin  |  Senha: password"
echo "  AMQP porta: 5672"
echo ""
echo "  Para rodar o chat:"
echo "    java -jar chat.jar $(curl -s ifconfig.me)"
echo "================================================================"
