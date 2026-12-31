#!/usr/bin/sh
# Find a suitable Java runtime (requires Java >= 21)
if [ -n "$JAVA_HOME" ] && [ -x "$JAVA_HOME/bin/java" ]; then
    JAVA_EXEC="$JAVA_HOME/bin/java"
else
    JAVA_EXEC="/usr/bin/java"
    # If the default java is not >= 21, try to find one under /usr/lib/jvm/
    if [ -x "$JAVA_EXEC" ]; then
        DEFAULT_VER=$("$JAVA_EXEC" -version 2>&1 | awk -F '"' '/version/ {print $2}' | cut -d. -f1)
        if [ -z "$DEFAULT_VER" ] || [ "$DEFAULT_VER" -lt 21 ]; then
            for jvm in /usr/lib/jvm/java-*-openjdk /usr/lib/jvm/java-*; do
                if [ -x "$jvm/bin/java" ]; then
                    JVM_VER=$(basename "$jvm" | sed -E 's/java-([0-9]+)-.*/\1/')
                    case "$JVM_VER" in
                        [0-9]*)
                            if [ "$JVM_VER" -ge 21 ]; then
                                JAVA_EXEC="$jvm/bin/java"
                                break
                            fi
                            ;;
                    esac
                fi
            done
        fi
    fi
fi

exec_jar() {
    exec "$JAVA_EXEC" -jar '/usr/share/java/snpEff/snpSift.jar' "${@}"
}

USE_DEFAULT_CONFIG=1
if [ "$#" -eq 0 ] || [ -f "./snpEff.config" ]; then
    USE_DEFAULT_CONFIG=0
else
    case "$1" in
        -h|-help|--help|-version)
            USE_DEFAULT_CONFIG=0
            ;;
    esac
fi

if [ "$USE_DEFAULT_CONFIG" -eq 1 ]; then
    for arg in "$@"; do
        case "$arg" in
            -c|-C|-config|-Config|-CONFIG)
                USE_DEFAULT_CONFIG=0
                break
                ;;
        esac
    done
fi

if [ "$USE_DEFAULT_CONFIG" -eq 1 ]; then
    CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/snpeff"
    USER_CONFIG="$CONFIG_DIR/snpEff.config"
    if [ ! -f "$USER_CONFIG" ]; then
        mkdir -p "$CONFIG_DIR"
        cp '/usr/share/java/snpEff/snpEff.config' "$USER_CONFIG"
        if [ -n "$XDG_DATA_HOME" ]; then
            sed -i "s|~/.local/share/snpeff|$XDG_DATA_HOME/snpeff|g" "$USER_CONFIG"
        fi
    fi
    exec_jar "${@}" -c "$USER_CONFIG"
else
    exec_jar "${@}"
fi