#!/bin/bash
# Opens files whose names need encoding in a URL (steps/open-file-url.steps) and checks the URLs the app asked for.
# The offscreen platform cannot open files; it prints "This plugin does not support QPlatformServices::openDocument()
# for 'URL'" with the URL as QUrl::toString() shows it: "#" and "%" stay encoded, a space and "ž" do not.
# Usage: open-file-url.sh HOME APPLICATION
TEST_HOME=$1

output=$(QT_FORCE_STDERR_LOGGING=1 "$(dirname "$0")/ui-steps-home.sh" "$@" 2>&1)
status=$?
echo "$output"
if [ $status -ne 0 ]; then
    echo "FAIL  the steps failed"
    exit 1
fi

FAILED=0
for name in 'a b%231%25.png' 'žluť.png'; do
    if echo "$output" | grep -qF "openDocument() for 'file://$TEST_HOME/Pictures/$name'"; then
        echo "PASS  $name"
    else
        echo "FAIL  $name"
        FAILED=1
    fi
done
exit $FAILED
