#FROM alpine:latest
FROM alpine:3.20.2

#ARG COUNTRY
#ARG PROXY_PORT
ENV COUNTRY=''
ENV PROXY_PORT=''
ENV VPN_CONFIG=''

#EXPOSE ${PROXY_PORT}

#RUN apk update && apk add tinyproxy nano bash openvpn openresolv supervisor
RUN apk add --no-cache tinyproxy nano bash openvpn supervisor curl iptables
RUN mkdir -p /var/run/tinyproxy /var/log/tinyproxy /srv/entrypoint && \
    chown nobody:nobody /var/run/tinyproxy /var/log/tinyproxy

COPY conf/tinyproxy/tinyproxy.conf /etc/tinyproxy/tinyproxy.conf
COPY conf/openvpn/. /etc/openvpn/
#COPY conf/passwd.proton /etc/openvpn
#COPY conf/update-resolv-conf /etc/openvpn
COPY entrypoint.sh /srv/entrypoint.sh
COPY conf/supervisor/*.conf /etc/supervisor/conf.d/
COPY run-proxy.sh /usr/local/bin/proxyvpn

ENTRYPOINT ["/srv/entrypoint.sh"]

#CMD ["/bin/sh", "-c", "/usr/bin/supervisord -c /etc/supervisor/conf.d/supervisord.conf"]
