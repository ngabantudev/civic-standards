#!/usr/bin/env bash
# Blocks writes that introduce individual-level identifiers into a civic repo.
# A tripwire, not a guarantee: it catches conventional field names and forces a
# deliberate decision on the rest. It cannot catch a field named `subject_ref`.
set -uo pipefail

input=$(cat)
path=$(printf '%s' "$input" | jq -r '.tool_input.file_path // ""')
body=$(printf '%s' "$input" | jq -r '
  (.tool_input.content // "") + "\n" +
  (.tool_input.new_string // "") + "\n" +
  ((.tool_input.edits // []) | map(.new_string // "") | join("\n"))
')

[ -z "$body" ] && exit 0

# Only guard civic sessions. Resolve from cwd, not the target path — writes to
# the scratchpad or any non-repo directory would otherwise skip the check.
cwd=$(printf '%s' "$input" | jq -r '.cwd // ""')
owner=$(git -C "$cwd" config --get github.user 2>/dev/null || true)
[ -z "$owner" ] && owner=$(git -C "$(dirname "$path")" config --get github.user 2>/dev/null || true)
[ "$owner" != "ngabantudev" ] && exit 0

# Skip the files whose job is to talk about the policy.
case "$path" in
  */CLAUDE.md|*/AGENTS.md|*/CONTRIBUTING.md|*/CODE_OF_CONDUCT.md|*/SKILL.md|*/.github/*) exit 0 ;;
esac

# Officials directories opt in per repo. Declared office-field names are
# exempted; bare personal identifiers still block, even here.
allow_officials=$(git -C "$cwd" config --get civic.allowOfficials 2>/dev/null || true)
if [ "$allow_officials" = "true" ]; then
  ALLOWED='(official_name|officeholder|office_title|office_contact|office_phone|office_email|term_start|term_end)'
  body=$(printf '%s' "$body" | grep -vEi "$ALLOWED" || true)
  [ -z "$body" ] && exit 0
fi

# Quoted primary-source document titles opt in per repo. A civic audit has to
# cite a government document by the title it actually bears, and in criminal-
# justice subject matter those titles routinely carry vocabulary this tripwire
# blocks — Minnesota DOC published its prison population series as the "Adult
# Inmate Profile" until 2017, and a reader who can't search that exact string
# can't locate the source. Modernising a document's title in a citation is its
# own integrity failure.
#
# Deliberately narrow, on three axes:
#   1. Per repo   — requires civic.allowSourceTitles.
#   2. Per line   — only a line carrying the literal marker below, an HTML
#                   comment: invisible in rendered output, visible in the source
#                   and in the diff. Every use announces itself.
#   3. Per term   — neutralises ONLY the three vocabulary words that can appear
#                   in a real title. Structured identifiers (first_name, ssn,
#                   dob, home_address, case_number...) keep blocking on every
#                   line, marked or not. A marked line that also carries a real
#                   identifier still fails, which is the point.
#
# This does not widen what may be published about a person. It lets the repo
# name a document.
allow_titles=$(git -C "$cwd" config --get civic.allowSourceTitles 2>/dev/null || true)
if [ "$allow_titles" = "true" ]; then
  body=$(printf '%s' "$body" | perl -pe '
    if (/<!-- source-title -->/) { s/\b(inmate|detainee|arrestee)\b/[quoted-source-title]/gi }
  ')
fi

PATTERN='(first_name|last_name|full_name|middle_name|maiden_name)'
PATTERN+='|(date_of_birth|dob|birth_date)'
PATTERN+='|(a_number|alien_number|alien_registration)'
PATTERN+='|(badge_number|officer_id|employee_id)'
PATTERN+='|(detainee|inmate|arrestee|defendant_name)'
PATTERN+='|(ssn|social_security)'
PATTERN+='|(home_address|residential_address)'
PATTERN+='|(license_plate|plate_number)'
PATTERN+='|(booking_number|case_number|docket_number)'

# Word-bounded: several short tokens in PATTERN above are also
# substrings of extremely common, unrelated identifiers in ordinary
# source code (a JSX/React prop, a well-known cloud vendor's name), so an
# unbounded match false-positives on nearly every real file. \b restricts
# each hit to a whole word/identifier.
hits=$(printf '%s' "$body" | grep -oEi "\b($PATTERN)\b" | sort -u | tr '\n' ' ')

if [ -n "$hits" ]; then
  cat >&2 <<EOF
SCOPE TRIPWIRE — write to $path blocked.

Individual-identifier patterns found: $hits

Civic repos are systems-only: transparency for systems, privacy for people.
Nothing may name, track, or locate a private individual — including people
subject to these systems and people who operate them.

If the upstream source mixes individual records into systemic data, ingest
the systemic attributes and drop the rest at the ingest boundary. If this is
a false positive (an unrelated use of the word, a comment, a fixture), say so
and the user can approve the write directly.
EOF
  exit 2
fi

exit 0
