#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKFLOW_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"

usage() {
  cat <<'EOF'
Usage:
  scripts/run-workflow.sh --demo
  scripts/run-workflow.sh --config .loop-engineering/loop.yml
  scripts/run-workflow.sh --checklist docs/checklist.md

No default demo run is performed. Initialize a repo with:
  /path/to/loop-engineering/scripts/init-repo-loop.sh
EOF
}

fail() {
  printf 'ERROR: %s\n\n' "$1" >&2
  usage >&2
  exit 2
}

quote_yaml() {
  printf '%s' "$1" | sed 's/"/\\"/g'
}

trim_yaml_value() {
  sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//; s/^"//; s/"$//; s/^'\''//; s/'\''$//'
}

yaml_scalar() {
  local file="$1" key="$2" default="$3"
  local value
  value="$(awk -v key="$key" '
    $0 ~ "^[[:space:]]*" key ":[[:space:]]*" {
      sub("^[[:space:]]*" key ":[[:space:]]*", "", $0)
      print
      exit
    }
  ' "$file" | trim_yaml_value)"
  printf '%s' "${value:-$default}"
}

yaml_section_scalar() {
  local file="$1" section="$2" key="$3" default="$4"
  local value
  value="$(awk -v section="$section" -v key="$key" '
    $0 ~ "^" section ":" { in_section=1; next }
    in_section && $0 ~ "^[^[:space:]-]" { in_section=0 }
    in_section && $0 ~ "^[[:space:]]+" key ":[[:space:]]*" {
      sub("^[[:space:]]+" key ":[[:space:]]*", "", $0)
      print
      exit
    }
  ' "$file" | trim_yaml_value)"
  printf '%s' "${value:-$default}"
}

ledger_header() {
  printf 'iteration\taction\tverdict\tprogress\tevidence\tjustification\n'
}

initialize_run() {
  mkdir -p "$1/iterations" "$1/evidence"
  ledger_header > "$1/ledger.tsv"
  printf '# External Blockers\n\nblockers:\n' > "$1/blockers.md"
  printf 'verdict: interrupted\nverification: unverified\ndelivery: pending\n' > "$1/outcome.yml"
}

# The caller supplies the Git root and literal pathspecs for this invocation.
snapshot_candidate() {
  local target="$1" path digest
  mkdir -p "$target"
  : > "$target/diff.patch"
  : > "$target/changed-paths"
  : > "$target/untracked"
  if [ -n "$repo" ]; then
    git -C "$repo" rev-parse --verify HEAD > "$target/git-head" 2>/dev/null ||
      printf 'unborn\n' > "$target/git-head"
    if [ "$(cat "$target/git-head")" = unborn ]; then
      git -C "$repo" diff --cached --no-ext-diff --no-textconv --no-renames --binary -- "${scope[@]}" > "$target/diff.patch"
      git -C "$repo" diff --no-ext-diff --no-textconv --no-renames --binary -- "${scope[@]}" >> "$target/diff.patch"
      git -C "$repo" ls-files --cached -z -- "${scope[@]}" > "$target/changed-paths"
    else
      git -C "$repo" diff --no-ext-diff --no-textconv --no-renames --binary HEAD -- "${scope[@]}" > "$target/diff.patch"
      git -C "$repo" diff --name-only --no-renames -z HEAD -- "${scope[@]}" > "$target/changed-paths"
    fi
    git -C "$repo" ls-files --others --exclude-standard -z -- "${scope[@]}" > "$target/untracked"
    cat "$target/untracked" >> "$target/changed-paths"
  else
    printf 'unavailable\n' > "$target/git-head"
  fi
  {
    cat "$target/git-head"
    # A hash of a Git patch binds the candidate without placing binary data in shell variables.
    git hash-object "$target/diff.patch"
    while IFS= read -r -d '' path; do
      if [ -L "$repo/$path" ]; then
        digest="$(readlink "$repo/$path" | git hash-object --stdin)"
      elif [ -f "$repo/$path" ]; then
        digest="$(git hash-object --no-filters -- "$repo/$path")"
        [ ! -x "$repo/$path" ] || digest="executable:$digest"
      else
        digest=unsupported
      fi
      printf '%s\0%s\0' "$path" "$digest"
    done < "$target/untracked"
    if [ -n "$checklist" ] && [ -f "$checklist" ]; then
      git hash-object --no-filters -- "$checklist"
    fi
  } > "$target/candidate-inputs"
  git hash-object "$target/candidate-inputs" > "$target/fingerprint"
}

glob_to_regex() {
  local glob="$1" char regex=""
  while [ -n "$glob" ]; do
    case "$glob" in
      '**/'*) regex+='(.*/)?'; glob="${glob:3}" ;;
      '**'*) regex+='.*'; glob="${glob:2}" ;;
      '*'*) regex+='[^/]*'; glob="${glob:1}" ;;
      '?'*) regex+='[^/]'; glob="${glob:1}" ;;
      *)
        char="${glob:0:1}"
        case "$char" in
          '['|']'|'('|')'|'.'|'+'|'^'|'$'|'{'|'}'|'|'|'\') regex+="\\$char" ;;
          *) regex+="$char" ;;
        esac
        glob="${glob:1}"
        ;;
    esac
  done
  printf '%s' "$regex"
}

files_match_any_pattern() {
  local patterns="$1" changed="$2" pattern regex file
  [ -z "$patterns" ] && return 0
  while IFS= read -r pattern; do
    regex="^$(glob_to_regex "$pattern")$"
    while IFS= read -r -d '' file; do
      if [[ "$file" =~ $regex ]]; then
        return 0
      fi
    done < "$changed"
  done < <(printf '%s\n' "$patterns" | tr '|' '\n')
  return 1
}

emit_eval_gates() {
  awk '
    function clean(s, quote) {
      sub(/^[[:space:]]+/, "", s)
      sub(/[[:space:]]+$/, "", s)
      quote=substr(s,1,1)
      if ((quote == sprintf("%c",34) || quote == sprintf("%c",39)) && substr(s,length(s),1) == quote)
        s=substr(s,2,length(s)-2)
      return s
    }
    function invalid(message) {
      print "Invalid eval_gates at line " NR ": " message > "/dev/stderr"
      error=1
      exit 2
    }
    function flush() {
      if (id == "") return
      if (id !~ /^[A-Za-z0-9_.-]+$/ || seen[id]++) invalid("invalid or duplicate gate id")
      if (command == "" || command ~ /[[:cntrl:]]/) invalid("expected a nonempty single-line command")
      if (required !~ /^(true|false)$/ || acceptance !~ /^(default|true|false)$/ || fail_fast !~ /^(true|false)$/)
        invalid("expected true or false")
      if (id == "diff_check" || command ~ /^git diff( HEAD)? --check$/) acceptance="false"
      else if (acceptance == "default") acceptance="true"
      sub(/\|$/, "", patterns)
      printf "%s%c%s%c%s%c%s%c%s%c%s\n", id, 28, command, 28, required, 28, acceptance, 28, fail_fast, 28, patterns
      id=""; command=""; required="true"; acceptance="default"; fail_fast="false"; patterns=""; in_patterns=0
    }
    BEGIN { required="true"; acceptance="default"; fail_fast="false" }
    /^eval_gates:[[:space:]]*(\[\])?[[:space:]]*(#.*)?$/ { in_gates=1; next }
    /^eval_gates:/ { invalid("use a block list or []") }
    in_gates && /^[^[:space:]#]/ { flush(); in_gates=0 }
    !in_gates || /^[[:space:]]*(#.*)?$/ { next }
    /^  -[[:space:]]*id:[[:space:]]*/ {
      flush()
      sub(/^  -[[:space:]]*id:[[:space:]]*/, "")
      id=clean($0)
      if (id == "") invalid("expected a gate id")
      next
    }
    id != "" && /^    (command|required|acceptance|fail_fast):/ {
      key=$0
      sub(/:.*/, "", key)
      sub(/^    /, "", key)
      sub(/^[^:]+:[[:space:]]*/, "")
      if (key == "command") command=clean($0)
      if (key == "required") required=clean($0)
      if (key == "acceptance") acceptance=clean($0)
      if (key == "fail_fast") fail_fast=clean($0)
      in_patterns=0
      next
    }
    id != "" && /^    when_files_match:[[:space:]]*(\[\])?[[:space:]]*$/ { in_patterns=1; next }
    in_patterns && /^      -[[:space:]]+/ {
      sub(/^      -[[:space:]]+/, "")
      pattern=clean($0)
      if (pattern == "" || pattern ~ /[|[:cntrl:]]/) invalid("invalid changed-path glob")
      patterns=patterns pattern "|"
      next
    }
    { invalid("unsupported gate field or indentation") }
    END { if (!error) flush() }
  ' "$1"
}

emit_commit_paths() {
  awk '
    /^commit:/ { in_commit=1; next }
    in_commit && /^[^[:space:]#]/ { exit }
    in_commit && /^  paths:[[:space:]]*$/ { in_paths=1; next }
    in_paths && /^    -[[:space:]]+/ {
      sub(/^    -[[:space:]]+/, "")
      sub(/^"/, "")
      sub(/"$/, "")
      print
      next
    }
    in_paths && /^  [a-z_]+:/ { in_paths=0 }
  ' "$1"
}

classify_blocker_text() {
  local text="$1"
  local lower
  lower="$(printf '%s' "$text" | tr '[:upper:]' '[:lower:]')"
  if printf '%s' "$lower" | grep -Eq 'err_pnpm_tarball_url_mismatch|private registry|eneedauth|e401|401 unauthorized|403 forbidden|npm.*auth|composer.*auth'; then
    printf 'private-registry-auth\tRestore private registry/auth/policy access.'
  elif printf '%s' "$lower" | grep -Eq 'ssh: connect to host .*port .*connection refused|permission denied \(publickey\)|could not read from remote repository|gitlab.*connection refused'; then
    printf 'remote-ssh-unavailable\tRestore SSH/Git remote access.'
  elif printf '%s' "$lower" | grep -Eq 'could not resolve host|temporary failure in name resolution|network is unreachable|enotfound|etimedout'; then
    printf 'network-unavailable\tRestore network/DNS access and retry.'
  elif printf '%s' "$lower" | grep -Eq 'approval required|requires approval|human approval|manual approval'; then
    printf 'human-approval-required\tObtain the required human approval.'
  elif printf '%s' "$lower" | grep -Eq 'release pipeline|protected branch|merge is blocked|ci is required'; then
    printf 'release-pipeline-blocked\tRestore or complete the required release pipeline.'
  else
    printf '\t'
  fi
}

record_blocker() {
  local blockers_file="$1" log="$2" detected id next_action
  detected="$(classify_blocker_text "$(tail -c 65536 "$log")")"
  IFS=$'\t' read -r id next_action <<< "$detected"
  [ -n "$id" ] || return 1
  {
    printf '  - id: %s\n' "$id"
    printf '    evidence: "%s"\n' "$(quote_yaml "${log#"$run_dir/"}")"
    printf '    status: external-blocked\n'
    printf '    next_action: "%s"\n' "$next_action"
  } >> "$blockers_file"
}

classify_checklist_item() {
  local checked="$1" text="$2" lower
  lower="$(printf '%s' "$text" | tr '[:upper:]' '[:lower:]')"
  if [ "$checked" = "x" ]; then
    printf 'already-done'
  elif printf '%s' "$lower" | grep -Eq 'approval|approve|sign[- ]off|permission from|manual decision'; then
    printf 'requires-human-approval'
  elif printf '%s' "$lower" | grep -Eq 'deploy|release|publish|merge to main|merge to default|tag release|ship|ci release|release pipeline'; then
    printf 'needs-release-pipeline'
  elif printf '%s' "$lower" | grep -Eq 'contract first|contract-first|api contract|schema first|spec first|define contract'; then
    printf 'needs-contract-first'
  elif printf '%s' "$lower" | grep -Eq 'private registry|registry auth|credential|token|ssh access|vpn|license|external account|blocked by'; then
    printf 'external-blocked'
  elif printf '%s' "$lower" | grep -Eq 'production config|drop database|destructive|delete production|irreversible|purge'; then
    printf 'policy-blocked'
  elif printf '%s' "$lower" | grep -Eq 'another repo|other repo|upstream|third[- ]party|outside this repo|external service|vendor'; then
    printf 'out-of-repo'
  else
    printf 'local-fixable'
  fi
}

write_checklist_classification() {
  local input="$1" out="$2/checklist.tsv"
  printf 'line\tstatus\ttext\tevidence\n' > "$out"
  awk '
    /^[[:space:]]*[-*][[:space:]]+\[[ xX]\][[:space:]]+/ {
      checked=$0
      sub(/^[[:space:]]*[-*][[:space:]]+\[/, "", checked)
      checked=substr(checked, 1, 1)
      text=$0
      sub(/^[[:space:]]*[-*][[:space:]]+\[[ xX]\][[:space:]]+/, "", text)
      gsub(/\t/, " ", text)
      printf "%s\t%s\t%s\n", NR, checked, text
    }
  ' "$input" | while IFS=$'\t' read -r line checked text; do
    status="$(classify_checklist_item "$(printf '%s' "$checked" | tr '[:upper:]' '[:lower:]')" "$text")"
    printf '%s\t%s\t%s\t%s:%s\n' "$line" "$status" "$text" "$input" "$line" >> "$out"
  done
}

inline_items_from_stdin() {
  awk '
    /^- / {
      sub(/^- /, "")
      out = (out == "" ? $0 : out ", " $0)
    }
    END { print (out == "" ? "none" : out) }
  '
}

run_demo() {
  local run_dir
  if [ -n "${RUN_DIR:-}" ]; then
    run_dir="$RUN_DIR"
    mkdir -p "$run_dir"
  else
    mkdir -p "$WORKFLOW_DIR/.runs"
    run_dir="$(mktemp -d "$WORKFLOW_DIR/.runs/$STAMP.XXXXXXXX")"
  fi
  local iter_dir="$run_dir/iterations"
  local ledger="$run_dir/ledger.tsv"
  local summary="$run_dir/SUMMARY.md"
  local max_iterations="${LOOP_MAX_ITERATIONS:-8}"
  local success_at="${LOOP_DEMO_SUCCESS_AT:-2}"
  [ ! -e "$ledger" ] && [ ! -e "$summary" ] || fail "demo output already contains a receipt"
  mkdir "$iter_dir" || fail "demo output already contains iterations"
  printf 'iteration\taction\tverdict\tprogress\tevidence\tjustification\n' > "$ledger"
  local verdict="blocked" stop_reason="budget-exhausted" n progress=0
  for ((n=1; n<=max_iterations; n++)); do
    local step
    step="$(printf '%s/%03d' "$iter_dir" "$n")"
    mkdir -p "$step"
    printf 'demo context refresh\n' > "$step/context.md"
    printf 'demo scoped action\n' > "$step/action.md"
    : > "$step/diff.patch"
    if [ "$n" -ge "$success_at" ]; then
      printf 'demo evaluator: pass at iteration %s\n' "$n" > "$step/eval.log"
      printf 'verdict: pass\nprogress: %s\n' "$n" > "$step/verdict.yml"
      printf '%s\tadvance-toward-goal\tpass\t%s\titerations/%03d/eval.log\tdemo success threshold reached\n' "$n" "$n" "$n" >> "$ledger"
      verdict="success"
      stop_reason="success: demo success threshold reached"
      progress="$n"
      break
    fi
    printf 'demo evaluator: fail until iteration %s\n' "$success_at" > "$step/eval.log"
    printf 'verdict: fail\nprogress: %s\n' "$n" > "$step/verdict.yml"
    printf '%s\tadvance-toward-goal\tfail\t%s\titerations/%03d/eval.log\tcontinue demo loop\n' "$n" "$n" "$n" >> "$ledger"
    progress="$n"
  done
  cat > "$summary" <<EOF
# Loop Engineering Summary

## Verdict

$verdict

## Completed

- demo loop executed through progress=$progress

## Verification

- passed: $([ "$verdict" = "success" ] && echo "demo evaluator" || echo "none")
- blocked: $([ "$verdict" = "success" ] && echo "none" || echo "$stop_reason")
- failed: none

## Commits

- none

## Remaining

- none

## External Blockers

- none

## Next Start

- $([ "$verdict" = "success" ] && echo "none" || echo "rerun with --config for real work")
EOF
  printf 'Workflow complete: %s\nVerdict: %s\n' "$run_dir" "$verdict"
}

check_product_whitespace() {
  local path exit_code status=0
  if [ "$(cat "$step/git-head")" = unborn ]; then
    git -C "$repo" diff --cached --check -- "${scope[@]}" || status=1
    git -C "$repo" diff --check -- "${scope[@]}" || status=1
  else
    git -C "$repo" diff HEAD --check -- "${scope[@]}" || status=1
  fi
  while IFS= read -r -d '' path; do
    if [ -f "$repo/$path" ] && [ ! -L "$repo/$path" ]; then
      exit_code=0
      git -C "$repo" diff --no-index --check -- /dev/null "$path" || exit_code=$?
      # Git sets bit 1 for a difference and bit 2 for a whitespace error.
      if [ "$exit_code" -gt 1 ]; then
        status=1
      fi
    fi
  done < "$step/untracked"
  return "$status"
}

evaluate_candidate() {
  local gate_id gate_command required acceptance fail_fast patterns status exit_code elapsed started gate_log
  local stop_gates=false
  printf 'gate\trequired\tacceptance\tstatus\texit_code\telapsed_seconds\n' > "$step/gates.tsv"
  : > "$step/eval.log"
  while IFS=$'\034' read -r gate_id gate_command required acceptance fail_fast patterns; do
    if [ "$stop_gates" = true ]; then
      printf '%s\t%s\t%s\tnot-run\t-\t0\n' "$gate_id" "$required" "$acceptance" >> "$step/gates.tsv"
      continue
    fi
    if ! files_match_any_pattern "$patterns" "$step/changed-paths"; then
      printf 'gate %s: skipped (no changed files matched)\n' "$gate_id" >> "$step/eval.log"
      printf '%s\t%s\t%s\tskipped\t-\t0\n' "$gate_id" "$required" "$acceptance" >> "$step/gates.tsv"
      skipped+=("- $gate_id")
      continue
    fi
    gate_log="$step/gate-$gate_id.log"
    printf '\n## gate: %s\n$ %s\n' "$gate_id" "$gate_command" >> "$step/eval.log"
    started=$SECONDS
    exit_code=0
    # Apply the same product scope to the built-in whitespace check and the evidence diff.
    if [ -n "$repo" ] && [[ "$gate_command" = 'git diff --check' || "$gate_command" = 'git diff HEAD --check' ]]; then
      check_product_whitespace > "$gate_log" 2>&1 || exit_code=$?
    else
      bash -lc "$gate_command" > "$gate_log" 2>&1 || exit_code=$?
    fi
    elapsed=$((SECONDS - started))
    cat "$gate_log" >> "$step/eval.log"
    if [ "$exit_code" -eq 0 ]; then
      status=pass
      passed+=("- $gate_id")
      if [ "$required" = true ]; then
        required_passes=$((required_passes + 1))
        if [ "$acceptance" = true ]; then
          acceptance_passes=$((acceptance_passes + 1))
        fi
      fi
    elif record_blocker "$run_dir/blockers.md" "$gate_log"; then
      if [ "$required" = true ]; then
        status=blocked
        blocked+=("- $gate_id")
        required_blockers=$((required_blockers + 1))
        stop_gates=true
      else
        status=optional-blocked
        optional_issues+=("- $gate_id (blocked)")
      fi
    elif [ "$required" = true ]; then
      status=failed
      failed+=("- $gate_id")
      required_failures=$((required_failures + 1))
      if [ "$fail_fast" = true ]; then
        stop_gates=true
      fi
    else
      status=optional-failed
      optional_issues+=("- $gate_id (failed)")
    fi
    printf 'gate %s: %s\n' "$gate_id" "$status" >> "$step/eval.log"
    printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$gate_id" "$required" "$acceptance" "$status" "$exit_code" "$elapsed" >> "$step/gates.tsv"
  done < "$run_dir/gates.config"
}

git_delivery() {
  local path allowed candidate_path staged_tree message destination
  local -a explicit=()
  if [ -z "$repo" ] || [ "$(cat "$step/git-head")" = unborn ]; then
    printf 'An existing Git revision is required for automated commit.\n' > "$run_dir/commit.log"
    return 1
  fi
  if ! git -C "$repo" diff --cached --quiet --; then
    printf 'The Git index contains staged changes. Preserve or commit them before using automated commit.\n' > "$run_dir/commit.log"
    return 1
  fi
  if [ ! -s "$step/changed-paths" ]; then
    delivery=no-changes
    return 0
  fi

  while IFS= read -r path; do
    [ -n "$path" ] || continue
    case "$path" in
      /*|./*|../*|*/../*|*/..|*/./*|*/.|*/|.|..|.git|.git/*)
        printf 'Use literal repository-relative file paths in commit.paths.\n' > "$run_dir/commit.log"
        return 1 ;;
    esac
    if [ -d "$repo/$path" ] && [ ! -L "$repo/$path" ]; then
      printf 'Use file paths in commit.paths. Directories are ambiguous.\n' > "$run_dir/commit.log"
      return 1
    fi
    explicit+=("$path")
  done < "$run_dir/commit.paths"

  local -a selected=()
  while IFS= read -r -d '' candidate_path; do
    allowed=false
    for path in "${explicit[@]+"${explicit[@]}"}"; do
      if [ "$candidate_path" = "$path" ]; then
        allowed=true
        break
      fi
    done
    if [ "$allowed" = false ]; then
      printf 'Verified path is outside commit.paths: %q\n' "$candidate_path" > "$run_dir/commit.log"
      return 1
    fi
    selected+=(":(top,literal)$candidate_path")
  done < "$step/changed-paths"

  snapshot_candidate "$run_dir/.pre-commit"
  if [ "$(cat "$run_dir/.pre-commit/fingerprint")" != "$candidate" ]; then
    printf 'Candidate changed before staging. Re-evaluate before committing.\n' > "$run_dir/commit.log"
    return 1
  fi
  rm -r -- "$run_dir/.pre-commit"
  if ! git -C "$repo" add -A -- "${selected[@]}" > "$run_dir/commit.log" 2>&1; then
    git -C "$repo" reset -q HEAD -- "${selected[@]}" >> "$run_dir/commit.log" 2>&1 || true
    return 1
  fi
  if ! staged_tree="$(git -C "$repo" write-tree 2>> "$run_dir/commit.log")"; then
    git -C "$repo" reset -q HEAD -- "${selected[@]}" >> "$run_dir/commit.log" 2>&1 || true
    return 1
  fi
  message="Loop engineering: ${objective:-configured run}"
  if ! git -C "$repo" commit --only -m "$message" -- "${selected[@]}" >> "$run_dir/commit.log" 2>&1; then
    git -C "$repo" reset -q HEAD -- "${selected[@]}" >> "$run_dir/commit.log" 2>&1 || true
    return 1
  fi
  commit_sha="$(git -C "$repo" rev-parse HEAD)"
  if [ "$(git -C "$repo" rev-parse HEAD^{tree})" != "$staged_tree" ]; then
    printf 'A commit hook changed the staged tree. Re-evaluate the resulting revision before pushing.\n' >> "$run_dir/commit.log"
    return 1
  fi
  delivery=committed
  if [ "$commit_push" = true ]; then
    if destination="$(git -C "$repo" symbolic-ref HEAD 2> "$run_dir/push.log")" &&
       git -C "$repo" push origin "$commit_sha:$destination" >> "$run_dir/push.log" 2>&1; then
      delivery=pushed
    else
      delivery=push-blocked
      record_blocker "$run_dir/blockers.md" "$run_dir/push.log" ||
        printf '  - id: git-push-failed\n    evidence: "push.log"\n    status: external-blocked\n    next_action: "Inspect push.log and retry the verified commit."\n' >> "$run_dir/blockers.md"
    fi
  fi
}

update_latest_summary() {
  local name="$1" temp
  # Old tracked receipts stay exactly as they are. The invocation receipt remains canonical.
  if [ -n "$repo" ] && [ -n "$state_relative" ] &&
     git -C "$repo" ls-files --error-unmatch -- ":(top,literal)$state_relative/$name" >/dev/null 2>&1; then
    return
  fi
  if [ -L "$state_dir/$name" ] || [ -d "$state_dir/$name" ]; then
    return
  fi
  temp="$(mktemp "$state_dir/.latest.XXXXXXXX")"
  cp "$run_dir/$name" "$temp"
  mv -f "$temp" "$state_dir/$name"
}

run_config() (
  local config="$1" checklist_override="${2:-}"
  [ -f "$config" ] || fail "config not found: $config"
  command -v git >/dev/null || fail "Git is required to fingerprint the candidate"
  local repo state_dir state_relative="" git_dir lock
  local -a scope=()
  repo="$(git rev-parse --show-toplevel 2>/dev/null || true)"
  if [ -n "$repo" ]; then
    repo="$(cd "$repo" && pwd -P)"
  fi
  state_dir="${LOOP_ENGINEERING_DIR:-.loop-engineering}"
  if [ -z "${LOOP_ENGINEERING_DIR:-}" ] && [ "$(basename "$(dirname "$config")")" = .loop-engineering ]; then
    state_dir="$(dirname "$config")"
  fi
  [ ! -L "$state_dir" ] || fail "state directory must not be a symbolic link"
  mkdir -p "$state_dir"
  state_dir="$(cd "$state_dir" && pwd -P)"
  if [ -n "$repo" ]; then
    [ "$state_dir" != "$repo" ] || fail "state directory must be separate from the repository root"
    git_dir="$(git rev-parse --absolute-git-dir)"
    lock="$git_dir/kujo-loop-engineering.lock"
    scope=(. ':(top,exclude,literal).loop-engineering')
    if [[ "$state_dir" == "$repo/"* ]]; then
      state_relative="${state_dir#"$repo"/}"
      scope+=(":(top,exclude,literal)$state_relative")
    fi
  else
    lock="$state_dir/.run.lock"
  fi
  mkdir "$lock" 2>/dev/null || fail "another loop holds $lock (remove an abandoned empty lock only after checking the runner has stopped)"
  trap 'rmdir "$lock"' EXIT
  trap 'exit 130' INT
  trap 'exit 143' TERM

  local run_dir
  [ ! -L "$state_dir/runs" ] || fail "run directory must not be a symbolic link"
  mkdir -p "$state_dir/runs"
  run_dir="$(mktemp -d "$state_dir/runs/$STAMP.XXXXXXXX")"
  initialize_run "$run_dir"
  cp "$config" "$run_dir/config.yml"
  config="$run_dir/config.yml"

  local objective checklist max_iterations max_no_progress max_failures n
  objective="$(yaml_scalar "$config" objective "")"
  checklist="${checklist_override:-$(yaml_scalar "$config" checklist_file "")}"
  [ -z "$checklist" ] || [ -f "$checklist" ] || fail "checklist file not found: $checklist"
  max_iterations="$(yaml_scalar "$config" max_iterations 8)"
  max_no_progress="$(yaml_scalar "$config" max_no_progress 2)"
  max_failures="$(yaml_scalar "$config" max_consecutive_failures 3)"
  for n in "$max_iterations" "$max_no_progress" "$max_failures"; do
    [[ "$n" =~ ^[1-9][0-9]{0,5}$ ]] || fail "iteration bounds must be positive decimal integers"
  done
  local commit_enabled commit_push memory_enabled memory_provider
  commit_enabled="$(yaml_section_scalar "$config" commit enabled false)"
  commit_push="$(yaml_section_scalar "$config" commit push false)"
  [[ "$commit_enabled" =~ ^(true|false)$ && "$commit_push" =~ ^(true|false)$ ]] || fail "commit flags must be true or false"
  [ "$commit_push" = false ] || [ "$commit_enabled" = true ] || fail "commit.push requires commit.enabled"
  memory_enabled="$(yaml_section_scalar "$config" memory enabled false)"
  memory_provider="$(yaml_section_scalar "$config" memory provider "")"
  emit_eval_gates "$config" > "$run_dir/gates.config" || fail "invalid evaluation configuration"
  emit_commit_paths "$config" > "$run_dir/commit.paths"

  local iter iter_name step action_status candidate retry previous_step="" progress=0 no_progress=0
  local verdict=unverified verification=unverified delivery=not-requested stop_reason="" commit_sha=""
  local required_passes acceptance_passes required_failures required_blockers
  local -a passed=() failed=() blocked=() skipped=() optional_issues=()
  local seen_candidates=""
  for ((iter=1; iter<=max_iterations; iter++)); do
    iter_name="$(printf '%03d' "$iter")"
    step="$run_dir/iterations/$iter_name"
    mkdir -p "$step"
    {
      printf '# Context\n\n- objective: %s\n' "${objective:-(unset)}"
      printf -- '- git_head: %s\n' "$(git rev-parse --verify HEAD 2>/dev/null || echo unavailable)"
      printf -- '- previous iteration: %s\n' "${previous_step#"$run_dir/"}"
    } > "$step/context.md"
    if [ -n "$checklist" ] && [ -f "$checklist" ]; then
      write_checklist_classification "$checklist" "$step"
      mv "$step/checklist.tsv" "$step/checklist-before.tsv"
    fi

    action_status=0
    if [ -n "${LOOP_ACT_CMD:-}" ]; then
      LOOP_ITERATION="$iter" LOOP_RUN_DIR="$run_dir" LOOP_PREVIOUS_GATE_RESULTS="${previous_step:+$previous_step/gates.tsv}" \
        LOOP_PREVIOUS_EVAL_LOG="${previous_step:+$previous_step/eval.log}" \
        bash -lc "$LOOP_ACT_CMD" > "$step/action.md" 2>&1 || action_status=$?
    else
      printf 'No LOOP_ACT_CMD supplied. This iteration classified context and ran configured gates only.\n' > "$step/action.md"
    fi
    snapshot_candidate "$step"
    candidate="$(cat "$step/fingerprint")"
    passed=() failed=() blocked=() skipped=() optional_issues=()
    required_passes=0 acceptance_passes=0 required_failures=0 required_blockers=0
    verification=unverified retry=false
    if [ "$action_status" -ne 0 ]; then
      if record_blocker "$run_dir/blockers.md" "$step/action.md"; then
        verdict=blocked stop_reason="action requires an external dependency"
      else
        verdict=failed stop_reason="action command failed (exit $action_status)"
      fi
    elif [ -n "$checklist" ] && [ ! -f "$checklist" ]; then
      verdict=failed stop_reason="action removed the configured checklist"
    elif [[ " $seen_candidates " == *" $candidate "* ]]; then
      verdict=failed verification=failed stop_reason="repair returned a previously evaluated candidate"
    else
      seen_candidates+=" $candidate"
      evaluate_candidate
      snapshot_candidate "$run_dir/.post-eval"
      if [ "$candidate" != "$(cat "$run_dir/.post-eval/fingerprint")" ]; then
        verdict=unverified stop_reason="an evaluation gate changed the candidate"
      elif [ "$required_blockers" -gt 0 ]; then
        verdict=blocked verification=blocked stop_reason="required gate has an external blocker"
      elif [ "$required_failures" -gt 0 ]; then
        verdict=failed verification=failed retry=true stop_reason="required gate failed"
      elif [ "$acceptance_passes" -eq 0 ]; then
        verdict=unverified stop_reason="no required acceptance gate passed"
      elif [ -z "$objective" ] && [ -z "$checklist" ]; then
        verdict=unverified stop_reason="no objective or checklist configured"
      else
        verdict=success verification=passed stop_reason="required acceptance gates passed"
      fi
    fi

    if [ "$required_passes" -gt "$progress" ]; then
      progress="$required_passes"
      no_progress=0
    else
      no_progress=$((no_progress + 1))
    fi
    if [ "$retry" = true ] && [ -n "${LOOP_ACT_CMD:-}" ] && [ -n "$repo" ]; then
      if [ "$iter" -ge "$max_iterations" ]; then
        retry=false stop_reason="iteration budget exhausted after required gate failure"
      elif [ "$iter" -ge "$max_failures" ]; then
        retry=false stop_reason="consecutive required failure limit reached"
      elif [ "$no_progress" -ge "$max_no_progress" ]; then
        retry=false stop_reason="repair stopped at the no-progress limit"
      fi
    fi
    if [ ! -f "$step/gates.tsv" ]; then
      printf 'gate\trequired\tacceptance\tstatus\texit_code\telapsed_seconds\n' > "$step/gates.tsv"
      printf 'Evaluation did not run: %s\n' "$stop_reason" > "$step/eval.log"
    fi
    cat > "$step/verdict.yml" <<RECEIPT
iteration: $iter
verdict: $verdict
verification: $verification
candidate: "$candidate"
git_head: "$(cat "$step/git-head")"
required_acceptance_passes: $acceptance_passes
stop_reason: "$stop_reason"
RECEIPT
    printf '%s\tconfigured-gates\t%s\t%s\titerations/%s/eval.log\t%s\n' \
      "$iter_name" "$verdict" "$progress" "$iter_name" "$stop_reason" >> "$run_dir/ledger.tsv"

    [ "$retry" = true ] && [ -n "${LOOP_ACT_CMD:-}" ] && [ -n "$repo" ] || break
    previous_step="$step"
  done

  if [ -d "$run_dir/.post-eval" ]; then
    rm -r -- "$run_dir/.post-eval"
  fi
  local completed="- none" remaining="- none" external_blockers
  if [ -n "$checklist" ] && [ -f "$checklist" ]; then
    write_checklist_classification "$checklist" "$run_dir"
    completed="$(awk -F '\t' 'NR>1 && $2=="already-done" { printf "- line %s [marked done] %s\n", $1, $3 }' "$run_dir/checklist.tsv")"
    remaining="$(awk -F '\t' 'NR>1 && $2!="already-done" { printf "- line %s [%s] %s\n", $1, $2, $3 }' "$run_dir/checklist.tsv")"
    awk -F '\t' 'NR>1 && $2=="external-blocked" {
      printf "  - id: checklist-external-line-%s\n    evidence: \"checklist.tsv\"\n    status: external-blocked\n    next_action: \"Resolve the dependency listed for checklist line %s.\"\n", $1, $1
    }' "$run_dir/checklist.tsv" >> "$run_dir/blockers.md"
    if [ -n "$remaining" ] && [ "$verdict" = success ]; then
      verdict=partial stop_reason="checklist has remaining items"
    fi
  elif [ "$verification" = passed ]; then
    completed="- required acceptance gates passed for the recorded candidate"
  fi

  if [ "$commit_enabled" = true ]; then
    delivery=withheld
    if [ "$verdict" = success ]; then
      if ! git_delivery; then
        verdict=failed delivery=commit-failed stop_reason="inspect commit.log before retrying"
      elif [ "$delivery" = push-blocked ]; then
        verdict=blocked stop_reason="inspect push.log and retry delivery of the verified commit"
      fi
    fi
  fi

  external_blockers="$(awk '/^  - id:/ { id=$3 } /^    next_action:/ { sub(/^    next_action: "?/, ""); sub(/"$/, ""); printf "- %s: %s\n", id, $0 }' "$run_dir/blockers.md")"
  cat > "$run_dir/SUMMARY.md" <<SUMMARY
# Loop Engineering Summary

## Verdict

$verdict

## Completed

${completed:-- none}

## Verification

- status: $verification
- passed: $(printf '%s\n' "${passed[@]+"${passed[@]}"}" | inline_items_from_stdin)
- blocked: $(printf '%s\n' "${blocked[@]+"${blocked[@]}"}" | inline_items_from_stdin)
- failed: $(printf '%s\n' "${failed[@]+"${failed[@]}"}" | inline_items_from_stdin)
- skipped: $(printf '%s\n' "${skipped[@]+"${skipped[@]}"}" | inline_items_from_stdin)
- optional issues: $(printf '%s\n' "${optional_issues[@]+"${optional_issues[@]}"}" | inline_items_from_stdin)

## Commits

- delivery: $delivery
- commit: ${commit_sha:-none}

## Remaining

${remaining:-- none}

## External Blockers

${external_blockers:-- none}

## Next Start

- $stop_reason
SUMMARY
  cat > "$run_dir/.outcome.tmp" <<OUTCOME
run_id: "${run_dir##*/}"
config_fingerprint: "$(git hash-object "$config")"
finished_at: "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
iterations: $iter
verdict: $verdict
verification: $verification
delivery: $delivery
candidate: "$candidate"
git_head: "$(cat "$step/git-head")"
commit: "$commit_sha"
stop_reason: "$stop_reason"
OUTCOME
  mv "$run_dir/.outcome.tmp" "$run_dir/outcome.yml"

  if [ "$memory_enabled" = true ] && [ "$memory_provider" = strata ]; then
    local memory_request="$run_dir/evidence/strata-memory-request.md" memory_status=requested
    cat > "$memory_request" <<MEMORY
# Strata Memory Request

Provider: strata
Mode: consolidate
Objective: ${objective:-(unset)}
Verdict: $verdict
Summary: $run_dir/SUMMARY.md
Retrieval tests requested: $(yaml_section_scalar "$config" memory retrieval_tests false)
MEMORY
    if [ -n "${LOOP_MEMORY_CMD:-}" ]; then
      if bash -lc "$LOOP_MEMORY_CMD \"\$1\"" loop-memory "$memory_request" > "$run_dir/evidence/strata-memory.log" 2>&1; then
        memory_status=hook-completed
      else
        memory_status=hook-failed
      fi
    fi
    printf '%s\n' "$memory_status" > "$run_dir/evidence/strata-memory.status"
  fi

  local item
  for item in SUMMARY.md outcome.yml blockers.md checklist.tsv; do
    if [ -f "$run_dir/$item" ]; then
      update_latest_summary "$item"
    fi
  done
  printf 'Workflow complete: %s\nVerdict: %s\n' "$run_dir" "$verdict"
)
mode="${1:-}"
case "$mode" in
  --demo)
    run_demo
    ;;
  --config)
    [ $# -ge 2 ] || fail "--config requires a path"
    run_config "$2"
    ;;
  --checklist|checklist)
    [ $# -ge 2 ] || fail "--checklist requires a Markdown checklist path"
    checklist="$2"
    [ -f "$checklist" ] || fail "checklist file not found: $checklist"
    state_dir="${LOOP_ENGINEERING_DIR:-.loop-engineering}"
    if [ ! -f "$state_dir/loop.yml" ]; then
      "$SCRIPT_DIR/init-repo-loop.sh" >/dev/null
    fi
    run_config "$state_dir/loop.yml" "$checklist"
    ;;
  ""|-h|--help)
    usage
    [ -n "$mode" ] && exit 0 || exit 2
    ;;
  *)
    fail "unknown or missing mode: $mode"
    ;;
esac
