#!/bin/sh

# Starts the product JVM. The IDE's Java debugger attaches to this JVM over JDWP, so the agent is
# started on it - and only when DIRIGIBLE_JAVA_DEBUG_JDWP_PORT is set, the same setting the Debugger
# view attaches to. The agent listens on the loopback address only: the debugger connects from inside
# the container, and JDWP has no authentication, so the port is never published.
#
# Pass the agent through this variable and not through JAVA_TOOL_OPTIONS: every JVM the product
# starts (the Java language server) would inherit that one and fail to listen on the same port.

# A JVM refuses to load the JDWP agent twice and exits, so the agent is not added when one of the
# JVM's own option variables already starts it. JDWP_AGENT is reset first: a variable of that name
# inherited from the environment must never reach the command line.
JDWP_AGENT=
if [ -n "${DIRIGIBLE_JAVA_DEBUG_JDWP_PORT}" ]; then
    case "${JAVA_TOOL_OPTIONS} ${JDK_JAVA_OPTIONS} ${_JAVA_OPTIONS}" in
        *jdwp*)
            echo "DIRIGIBLE_JAVA_DEBUG_JDWP_PORT is set, but the JVM options already start a JDWP agent: not adding a second one." >&2
            ;;
        *)
            JDWP_AGENT="-agentlib:jdwp=transport=dt_socket,server=y,suspend=n,address=127.0.0.1:${DIRIGIBLE_JAVA_DEBUG_JDWP_PORT}"
            ;;
    esac
fi

# PropertiesLauncher (not -jar / JarLauncher) so AOT-compiled module jars dropped into /modules
# join the classpath (eclipse-dirigible/dirigible#6592). A missing or empty /modules is ignored.
exec java ${JDWP_AGENT:+"$JDWP_AGENT"} -XX:MaxRAMPercentage=50.0 -XX:+ExitOnOutOfMemoryError -XX:+UseCompactObjectHeaders \
    --add-opens java.base/java.lang=ALL-UNNAMED \
    --add-opens java.base/java.lang.reflect=ALL-UNNAMED \
    --add-opens java.base/java.nio=ALL-UNNAMED \
    -cp /codbex-helios.jar -Dloader.path=/modules org.springframework.boot.loader.launch.PropertiesLauncher "$@"
