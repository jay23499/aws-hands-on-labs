#!/bin/sh
set -e

echo "<h1>Project 04 - ${SERVER_NAME:-Security Lab}</h1><p>Jerry Williams - AWS Cloud Engineering</p>" \
  > /var/www/localhost/htdocs/index.html

ssh-keygen -A

/usr/sbin/sshd \
  -o PasswordAuthentication=no \
  -o KbdInteractiveAuthentication=no \
  -o PermitRootLogin=no

exec httpd -DFOREGROUND
