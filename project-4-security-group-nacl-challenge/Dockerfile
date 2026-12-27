FROM alpine:3.21

RUN apk add --no-cache \
    apache2 curl iptables iputils \
    openssh-server openssh-keygen netcat-openbsd \
    && mkdir -p /run/sshd

COPY scripts/start-server.sh /start-server.sh

RUN chmod +x /start-server.sh

CMD ["/start-server.sh"]
