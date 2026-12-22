#!/usr/bin/env bash

set -u

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INTERPRETER="$ROOT/Interpreter"
TEST_DIR="$ROOT/testsuite/good"

make -C "$ROOT" Interpreter || exit 1

actual="$(mktemp)"
trap 'rm -f "$actual"' EXIT

passed=0
failed=0

for test in "$TEST_DIR"/*.bf; do
    name="$(basename "$test" .bf)"
    input="$TEST_DIR/$name.in"
    expected="$TEST_DIR/$name.out"

    if [[ ! -f "$expected" ]]; then
        echo "SKIP $name (missing .out)"
        continue
    fi

    if [[ -f "$input" ]]; then
        "$INTERPRETER" "$test" < "$input" > "$actual"
    else
        "$INTERPRETER" "$test" < /dev/null > "$actual"
    fi

    if [[ $? -eq 0 ]] && diff -q "$expected" "$actual" > /dev/null; then
        echo "PASS $name"
        ((passed += 1))
    else
        echo "FAIL $name"
        diff -u "$expected" "$actual" || true
        ((failed += 1))
    fi
done

echo
echo "$passed passed, $failed failed"

[[ "$failed" -eq 0 ]]
