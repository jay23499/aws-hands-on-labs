FROM public.ecr.aws/amazonlinux/amazonlinux:2023

RUN dnf install -y httpd && dnf clean all

COPY website/index.html /var/www/html/index.html

EXPOSE 80

CMD ["/usr/sbin/httpd", "-DFOREGROUND"]
