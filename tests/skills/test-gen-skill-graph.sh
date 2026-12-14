#!/bin/bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
generator="$REPO_ROOT/scripts/gen-skill-graph.sh"
fixture="$REPO_ROOT/tests/skills/fixtures/skill-graph"
scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT

if [[ ! -x "$generator" ]]; then
  echo "FAIL: expected an executable generator at $generator" >&2
  exit 1
fi

generate() {
  "$generator" --root "$fixture" "$@"
}

assert_check_fails() {
  local message="$1" status=0
  shift
  "$generator" "$@" >"$scratch/failure.log" 2>&1 || status=$?
  if [[ "$status" -ne 1 ]]; then
    echo "FAIL: $message (expected exit 1, got $status)" >&2
    cat "$scratch/failure.log" >&2
    exit 1
  fi
}

begin='<!-- BEGIN generated:skill-graph -->'
end='<!-- END generated:skill-graph -->'

generate >"$scratch/actual.md"
# Catch common-resource edges or missing grouping while retaining subset edges.
ruby - "$scratch/actual.md" <<'RUBY'
graph = File.read(ARGV.fetch(0))
group = graph[/^  subgraph all_skills\["All skills include"\]\n(.*?)^  end$/m, 1]
abort "FAIL: missing All skills include subgraph" unless group
["references/all.md", "scripts/skill/collect.sh"].each do |resource|
  id = group[/^    (\w+)\["#{Regexp.escape(resource)}"\]$/, 1]
  abort "FAIL: common resource missing from subgraph: #{resource}" unless id
  abort "FAIL: common resource has an edge: #{resource}" if graph.match?(/-->\|[^|]+\| #{id}$/)
end
id = graph[/^  (\w+)\["references\/shared\.md"\]$/, 1]
abort "FAIL: subset resource lost its edges" unless id &&
  graph.scan(/-->\|linked copy\| #{id}$/).size == 2
RUBY
diff -u "$fixture/expected.md" "$scratch/actual.md"

{
  printf '# Fixture\n\n%s\n' "$begin"
  cat "$fixture/expected.md"
  printf '%s\n\nText outside the generated block.\n' "$end"
} >"$scratch/current.md"
generate --check "$scratch/current.md"

sed 's/^flowchart LR$/flowchart TD/' "$scratch/current.md" >"$scratch/stale.md"
assert_check_fails 'changed graph direction' --root "$fixture" --check "$scratch/stale.md"

sed 's/^flowchart LR$/flowchart LR /' "$scratch/current.md" >"$scratch/whitespace.md"
assert_check_fails 'changed graph whitespace' --root "$fixture" --check "$scratch/whitespace.md"

cp -R "$fixture" "$scratch/inputs"
sed '/^ios-tuist-alpha references\/shared\.md$/d' "$fixture/scripts/skill-resources.manifest" \
  >"$scratch/inputs/scripts/skill-resources.manifest"
assert_check_fails 'removed manifest row for a still-linked reference' --root "$scratch/inputs" --check "$scratch/current.md"
# Removing one skill's only edge makes a common resource a subset resource.
sed '/^ios-tuist-gamma references\/all\.md$/d' "$fixture/scripts/skill-resources.manifest" \
  >"$scratch/inputs/scripts/skill-resources.manifest"
"$generator" --root "$scratch/inputs" >"$scratch/subset.md"
ruby - "$scratch/subset.md" <<'RUBY'
graph = File.read(ARGV.fetch(0))
id = graph[/^  (\w+)\["references\/all\.md"\]$/, 1]
abort "FAIL: formerly common resource must regain its two edges" unless id &&
  graph.scan(/-->\|copy\| #{id}$/).size == 2
RUBY
cp "$fixture/scripts/skill-resources.manifest" "$scratch/inputs/scripts/skill-resources.manifest"

skill='skills/ios-tuist-alpha/SKILL.md'
sed 's/ios-tuist-beta instead/ios-tuist-gamma instead/' "$fixture/$skill" >"$scratch/inputs/$skill"
assert_check_fails 'changed handoff in the folded description' --root "$scratch/inputs" --check "$scratch/current.md"

sed 's/references\/shared\.md/references\/copy-only.md/g' "$fixture/$skill" >"$scratch/inputs/$skill"
assert_check_fails 'changed link between two already copied references' --root "$scratch/inputs" --check "$scratch/current.md"

cp "$fixture/$skill" "$scratch/inputs/$skill"
cat >>"$scratch/inputs/$skill" <<'MARKDOWN'

Read the [new guide][New  Guide] and its [appendix][].

[new guide]: references/new-guide.md
[appendix]:
  references/appendix(v2).md
[unused]: references/unused.md
MARKDOWN
assert_check_fails 'added reference-style links' --root "$scratch/inputs" --check "$scratch/current.md"
"$generator" --root "$scratch/inputs" >"$scratch/new-links.md"
grep -Fq '["references/new-guide.md"]' "$scratch/new-links.md"
grep -Fq '["references/appendix(v2).md"]' "$scratch/new-links.md"
if grep -Fq '["references/unused.md"]' "$scratch/new-links.md"; then
  echo 'FAIL: an unused reference definition should not add a graph node' >&2
  exit 1
fi

printf '# No markers\n' >"$scratch/no-markers.md"
printf '%s\n' "$begin" >"$scratch/no-end.md"
printf '%s\n%s\n' "$end" "$begin" >"$scratch/reversed.md"
cat "$scratch/current.md" "$scratch/current.md" >"$scratch/duplicate.md"
printf '%s\n%s\n%s\n' "$begin" "$begin" "$end" >"$scratch/nested.md"
sed 's/^<!-- END generated:/<!--  END generated:/' "$scratch/current.md" >"$scratch/malformed.md"
for case in no-markers no-end reversed duplicate nested malformed; do
  assert_check_fails "$case markers" --root "$fixture" --check "$scratch/$case.md"
done

check_doc_links() {
  ruby -ruri -r "$REPO_ROOT/scripts/lib/skill-markdown" - "$1" <<'RUBY'
root = ARGV.fetch(0)
documents = ["README.md"] + Dir.glob("docs/skills/*.md", base: root)
problems = []
checked = 0

documents.each do |document|
  file = File.join(root, document)
  SkillMarkdown.each_link(File.read(file, encoding: "UTF-8")) do |target, number|
    next if target.empty? || target.start_with?("#", "?", "/") || target.match?(/\A[a-z][a-z0-9+.-]*:/i)

    path = URI::DEFAULT_PARSER.unescape(target.split(/[?#]/, 2).first)
    checked += 1
    problems << "#{document}:#{number}: missing relative link #{target}" unless File.exist?(File.expand_path(path, File.dirname(file)))
  end
end

abort problems.join("\n") unless problems.empty?
puts "checked #{checked} relative link(s) in #{documents.size} document(s)"
RUBY
}

# Run the same checker on small documents with known link targets.
mkdir -p "$scratch/doc-links/docs/skills"
touch "$scratch/doc-links/docs/skills/guide(v2).md"
printf '[Guide](docs/skills/guide(v2).md)\n' >"$scratch/doc-links/README.md"
doc_tests_failed=0
if ! check_doc_links "$scratch/doc-links" >"$scratch/doc-links.log" 2>&1; then
  echo 'FAIL: existing link with balanced parentheses should pass' >&2
  cat "$scratch/doc-links.log" >&2
  doc_tests_failed=1
fi

assert_missing_doc_link() {
  local name="$1" target="$2" status=0
  check_doc_links "$scratch/doc-links" >"$scratch/doc-links.log" 2>&1 || status=$?
  if [[ "$status" -ne 1 ]] || ! grep -Fxq "README.md:1: missing relative link $target" "$scratch/doc-links.log"; then
    echo "FAIL: $name should report missing $target (got exit $status)" >&2
    cat "$scratch/doc-links.log" >&2
    return 1
  fi
}

printf '[Broken link](\n  missing.md)\n' >"$scratch/doc-links/README.md"
assert_missing_doc_link 'multiline link' 'missing.md' || doc_tests_failed=1

printf '[![Preview](missing.png)](docs/skills/guide(v2).md)\n' >"$scratch/doc-links/README.md"
assert_missing_doc_link 'linked image' 'missing.png' || doc_tests_failed=1

printf '[beta][workflow](missing.md)\n' >"$scratch/doc-links/README.md"
assert_missing_doc_link 'inline link after an undefined reference' 'missing.md' || doc_tests_failed=1

cat >"$scratch/doc-links/README.md" <<'MARKDOWN'
[![Preview](preview.png)](docs/skills/guide(v2).md)

[beta][workflow](literal.md)

[workflow]: docs/skills/guide(v2).md
MARKDOWN
touch "$scratch/doc-links/preview.png"
if ! check_doc_links "$scratch/doc-links" >"$scratch/doc-links.log" 2>&1 ||
   ! grep -Fxq 'checked 3 relative link(s) in 2 document(s)' "$scratch/doc-links.log"; then
  echo 'FAIL: the linked image, enclosing link, and defined reference should resolve' >&2
  cat "$scratch/doc-links.log" >&2
  doc_tests_failed=1
fi
test "$doc_tests_failed" -eq 0

check_doc_links "$REPO_ROOT"

echo 'PASS: skill graph generation and drift checks'
