#!/usr/bin/env bash
set -eu
parts_dir=$(cd "$(dirname "$0")/.." && pwd)
check_dir=$(mktemp -d)
trap 'rm -rf "$check_dir"' EXIT
kotlin_compiler=${KOTLINC:-kotlinc}
# Host tests have no aapt-generated R class. Only expose names present in
# the real default resources so a removed string also breaks this test.
python3 - "$parts_dir/XiaomiStylus/res/values/strings.xml" > "$check_dir/R.java" <<'PYTHON'
import sys
from xml.etree import ElementTree
print("package org.lineageos.xiaomistylus; public final class R { public static final class string {")
for i, node in enumerate(ElementTree.parse(sys.argv[1]).findall("string"), 1):
    name = node.get("name")
    if name.startswith("pen_model_"):
        print(f"public static final int {name} = {i};")
print("} }")
PYTHON
javac -d "$check_dir" "$check_dir/R.java" "$parts_dir/tests/Log.java" \
    "$parts_dir/tests/UEventObserver.java" \
    "$parts_dir/tests/InputDevice.java" \
    "$parts_dir/XiaomiStylus/src/org/lineageos/xiaomistylus/MippProtocol.java"
"$kotlin_compiler" -classpath "$check_dir" \
    "$parts_dir/XiaomiStylus/src/org/lineageos/xiaomistylus/MippSession.kt" \
    "$parts_dir/XiaomiStylus/src/org/lineageos/xiaomistylus/PenUEventObserver.kt" \
    "$parts_dir/XiaomiStylus/src/org/lineageos/xiaomistylus/XiaomiStylusDevice.kt" \
    "$parts_dir/tests/MippSessionTest.kt" "$parts_dir/tests/PenUEventTest.kt" \
    -include-runtime -d "$check_dir/tests.jar"
java -cp "$check_dir/tests.jar:$check_dir" org.lineageos.xiaomistylus.MippSessionTestKt
