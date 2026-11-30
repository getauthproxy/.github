#!/usr/bin/env bash
# Apply getauthproxy's standard settings to one repository, with the GitHub CLI.
#
#   scripts/apply-repo-settings.sh getauthproxy/cli "rust / fmt + clippy" "rust / cargo-deny" ...
#
# Arguments after the repository are the required status check names (job names as GitHub shows
# them, e.g. "<caller job> / <reusable job>"). Each step reports OK or FAILED and the script goes on:
# rulesets, secret scanning and code scanning need a public repository on GitHub Free, so run it
# again after a private repository goes public. Needs a token with admin rights on the repository.
set -uo pipefail

repo="${1:?usage: $0 owner/repo [required-check ...]}"
shift
checks=("$@")
failed=0

step() {
  local name="$1"; shift
  local out
  if out="$("$@" 2>&1)"; then
    echo "OK      $name"
  else
    echo "FAILED  $name: $(printf '%s' "$out" | tr '\n' ' ' | cut -c1-200)"
    failed=$((failed + 1))
  fi
}

# Merging: squash only, the PR title becomes the commit (Conventional Commits drive releases).
step "merge settings" gh api -X PATCH "repos/$repo" \
  -F allow_squash_merge=true -F allow_merge_commit=false -F allow_rebase_merge=false \
  -f squash_merge_commit_title=PR_TITLE -f squash_merge_commit_message=BLANK \
  -F delete_branch_on_merge=true -F allow_auto_merge=false -F allow_update_branch=true \
  -F has_wiki=false -F has_projects=false

# Actions: read-only GITHUB_TOKEN by default; allow Actions to open PRs (release-plz).
# The organization must allow it first (Settings → Actions → General → Workflow permissions),
# which needs an org owner.
step "actions token permissions" gh api -X PUT "repos/$repo/actions/permissions/workflow" \
  -f default_workflow_permissions=read -F can_approve_pull_request_reviews=true

# Security features.
step "dependabot alerts" gh api -X PUT "repos/$repo/vulnerability-alerts"
step "private vulnerability reporting" gh api -X PUT "repos/$repo/private-vulnerability-reporting"
step "secret scanning + push protection" gh api -X PATCH "repos/$repo" --input - <<JSON
{"security_and_analysis": {"secret_scanning": {"status": "enabled"},
  "secret_scanning_push_protection": {"status": "enabled"}}}
JSON
# CodeQL default setup picks the languages it finds (Rust and Actions in a Rust repository).
step "code scanning default setup (CodeQL)" \
  gh api -X PATCH "repos/$repo/code-scanning/default-setup" -f state=configured -f query_suite=default

# Ruleset on the default branch: PR required (squash), required checks, linear history,
# no force-push, no deletion. Repository admins may bypass through a pull request only, so a
# release PR opened with the default GITHUB_TOKEN (whose checks don't run) can still be merged.
checks_json="$(printf '%s\n' "${checks[@]+"${checks[@]}"}" | python3 -I -c '
import json, sys
print(json.dumps([{"context": c} for c in sys.stdin.read().splitlines() if c]))')"
ruleset="$(cat <<JSON
{
  "name": "main",
  "target": "branch",
  "enforcement": "active",
  "conditions": {"ref_name": {"include": ["~DEFAULT_BRANCH"], "exclude": []}},
  "bypass_actors": [{"actor_id": 5, "actor_type": "RepositoryRole", "bypass_mode": "pull_request"}],
  "rules": [
    {"type": "deletion"},
    {"type": "non_fast_forward"},
    {"type": "required_linear_history"},
    {"type": "pull_request", "parameters": {
      "required_approving_review_count": 0,
      "dismiss_stale_reviews_on_push": true,
      "require_code_owner_review": false,
      "require_last_push_approval": false,
      "required_review_thread_resolution": true,
      "allowed_merge_methods": ["squash"]}},
    {"type": "required_status_checks", "parameters": {
      "strict_required_status_checks_policy": false,
      "do_not_enforce_on_create": false,
      "required_status_checks": $checks_json}}
  ]
}
JSON
)"
existing=""
if list="$(gh api "repos/$repo/rulesets" --jq '.[] | select(.name == "main") | .id' 2>/dev/null)"; then
  existing="$list"
fi
if [ -n "$existing" ] && [ "$existing" -eq "$existing" ] 2>/dev/null; then
  step "ruleset main (update $existing)" gh api -X PUT "repos/$repo/rulesets/$existing" --input - <<<"$ruleset"
else
  step "ruleset main (create)" gh api -X POST "repos/$repo/rulesets" --input - <<<"$ruleset"
fi

echo "done: $failed step(s) failed"
[ "$failed" -eq 0 ]
