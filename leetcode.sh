#!/bin/sh

set -eu

URL="${1:-}"

if [ -z "$URL" ]; then
    echo "Usage: ./leetcode.sh <leetcode-url>"
    exit 1
fi

command -v jq >/dev/null 2>&1 || { echo "jq is required but not installed."; exit 1; }
command -v perl >/dev/null 2>&1 || { echo "perl is required but not installed."; exit 1; }
command -v curl >/dev/null 2>&1 || { echo "curl is required but not installed."; exit 1; }

case "$URL" in
    */problems/*) ;;
    *) echo "Invalid LeetCode URL (expected .../problems/<slug>/...)."; exit 1 ;;
esac

SLUG=$(printf '%s' "$URL" | sed -E 's|.*/problems/([^/?#]+).*|\1|')

echo "Fetching: $SLUG"

QUERY='query questionData($titleSlug: String!) {
  question(titleSlug: $titleSlug) {
    title
    content
    exampleTestcases
    codeSnippets { langSlug code }
  }
}'

PAYLOAD=$(jq -n --arg slug "$SLUG" --arg query "$QUERY" '{
    query: $query,
    variables: { titleSlug: $slug }
}')

DATA=$(curl -s 'https://leetcode.com/graphql/' \
    -H 'Content-Type: application/json' \
    -H "Referer: https://leetcode.com/problems/${SLUG}/" \
    -H 'User-Agent: Mozilla/5.0' \
    --data "$PAYLOAD")

TITLE=$(printf '%s' "$DATA" | jq -r '.data.question.title // empty')
CONTENT=$(printf '%s' "$DATA" | jq -r '.data.question.content // empty')
TESTCASES=$(printf '%s' "$DATA" | jq -r '.data.question.exampleTestcases // empty')
DART_CODE=$(printf '%s' "$DATA" | jq -r '.data.question.codeSnippets // [] | map(select(.langSlug == "dart")) | .[0].code // empty')

if [ -z "$TITLE" ]; then
    echo "Unable to fetch problem."
    exit 1
fi

if [ -z "$CONTENT" ]; then
    echo "Warning: no description returned (premium problem?)."
fi

if [ -z "$DART_CODE" ]; then
    echo "Dart code snippet unavailable."
    exit 1
fi

# Convert LeetCode's HTML description to plain text
clean_html() {
    perl -0pe '
        s{</(p|li|pre|ul|ol|div)>}{\n}gi;
        s{<br\s*/?>}{\n}gi;
        s{<[^>]+>}{}g;
        s{&nbsp;}{ }g;
        s{&lt;}{<}g;
        s{&gt;}{>}g;
        s{&quot;}{"}g;
        s{&#39;}{\x27}g;
        s{&amp;}{&}g;
        s{\*/}{* /}g;
        s{\n{3,}}{\n\n}g;
    '
}

DESCRIPTION=$(printf '%s\n' "$CONTENT" | clean_html)

# Parse the method signature from the Dart stub: "<return type>TAB<name>TAB<params>"
SIG=$(printf '%s\n' "$DART_CODE" | perl -ne '
    if (/^\s+([\w<>?,\s]+?)\s+(\w+)\s*\((.*)\)\s*\{/) { print "$1\t$2\t$3\n"; exit }
')

MAIN_BODY="  // Could not parse the method signature; call the solution manually."

if [ -n "$SIG" ]; then
    RET_TYPE=$(printf '%s' "$SIG" | cut -f1)
    METHOD_NAME=$(printf '%s' "$SIG" | cut -f2)
    PARAMS=$(printf '%s' "$SIG" | cut -f3)

    # Count top-level parameters (ignoring commas inside generics like Map<String, int>)
    NPARAMS=$(printf '%s' "$PARAMS" | perl -e '
        local $/; my $s = <STDIN>;
        $s =~ s/^\s+|\s+$//g;
        if ($s eq "") { print 0; exit }
        my ($n, $d) = (1, 0);
        for my $c (split //, $s) {
            $d++ if $c eq "<";
            $d-- if $c eq ">";
            $n++ if $c eq "," && $d == 0;
        }
        print $n;
    ')

    IS_VOID=0
    if [ "$RET_TYPE" = "void" ]; then
        IS_VOID=1
    fi

    case "$PARAMS" in
        *Node*) HAS_NODE=1 ;;
        *)      HAS_NODE=0 ;;
    esac

    if [ "$HAS_NODE" -eq 1 ]; then
        COMMENTED=$(printf '%s\n' "$TESTCASES" | sed 's/^/  \/\/ /')
        MAIN_BODY="  final solution = Solution();
  // Parameters use a custom node class, so build the inputs manually.
  // Example inputs (one argument per line):
$COMMENTED"
    elif [ "$NPARAMS" -gt 0 ]; then
        CALLS=$(printf '%s\n' "$TESTCASES" | awk -v n="$NPARAMS" -v m="$METHOD_NAME" -v isvoid="$IS_VOID" '
            length($0) == 0 { next }
            {
                vals[i++] = $0
                if (i == n) {
                    if (isvoid) {
                        print "  {"
                        args = ""
                        for (j = 0; j < n; j++) {
                            printf "    var a%d = %s;\n", j, vals[j]
                            args = args (j ? ", " : "") "a" j
                        }
                        printf "    solution.%s(%s);\n", m, args
                        print "    print(a0); // method returns void; showing the first argument"
                        print "  }"
                    } else {
                        args = ""
                        for (j = 0; j < n; j++) args = args (j ? ", " : "") vals[j]
                        printf "  print(solution.%s(%s));\n", m, args
                    }
                    i = 0
                }
            }
        ')
        MAIN_BODY="  final solution = Solution();
$CALLS"
    fi
fi

OUTPUT="lib/${SLUG}.dart"

cat > "$OUTPUT" <<EOF
/*
Problem: $TITLE

URL: $URL

Problem Description:
$DESCRIPTION
*/

void main(List<String> arguments) {
$MAIN_BODY
}

$DART_CODE
EOF

echo "Generated: $OUTPUT"
