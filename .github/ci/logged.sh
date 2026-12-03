#!/usr/bin/env bash
# Runs one workflow step, showing its output as usual and also saving it to
# $RUNNER_TEMP/build-logs/NN-<LOG_NAME>.log. Each job uploads that folder.
#
# Used as a workflow shell:
#   shell: bash .github/ci/logged.sh bash -leo pipefail {0}
#
# Must stay compatible with macOS's bash 3.2, and keep LF line endings (see
# .gitattributes).

log_dir="${RUNNER_TEMP//\\//}/build-logs"
mkdir -p "$log_dir"

# Steps of a job run one after another, so counting the files numbers them.
number=1
for existing in "$log_dir"/*.log; do
  if [ -e "$existing" ]; then
    number=$((number + 1))
  fi
done
log_file=$(printf '%s/%02d-%s.log' "$log_dir" "$number" "${LOG_NAME:-${GITHUB_ACTION:-step}}")

"$@" 2>&1 | tee "$log_file"

# The step's own exit code, not tee's.
exit "${PIPESTATUS[0]}"
