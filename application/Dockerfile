FROM amazoncorretto:25-alpine

VOLUME /tmp

RUN apk update && \
    apk add --no-cache \
    ttyd

RUN apk add git
RUN apk --no-cache add msttcorefonts-installer fontconfig && update-ms-fonts && fc-cache -f

COPY target/codbex-helios-[0-9]*.jar codbex-helios.jar
# The JVM options are in docker-entrypoint.sh, which adds a JDWP agent for the IDE's Java debugger when
# DIRIGIBLE_JAVA_DEBUG_JDWP_PORT is set (loopback only), and execs java so it stays PID 1.
COPY docker-entrypoint.sh /docker-entrypoint.sh
RUN chmod +x /docker-entrypoint.sh
ENTRYPOINT ["/docker-entrypoint.sh"]
EXPOSE 80
