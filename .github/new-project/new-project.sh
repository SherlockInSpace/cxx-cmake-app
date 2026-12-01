#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Ryan Sherlock
# SPDX-License-Identifier: MIT

# Writes a new project from this checkout with the template's name, owner,
# copyright and version replaced. .github/README.md, "Starting a project",
# explains it.
set -euo pipefail

usage() {
    cat <<'EOF'
usage: new-project.sh --owner OWNER [options] DIRECTORY

Writes a new project to DIRECTORY, which must be new or empty.

  --owner OWNER       GitHub user or organisation for the new repository
  --repo NAME         the repository's name (default: DIRECTORY's last part)
  --name NAME         the CMake project and C++ namespace (default: the
                      repository's name in lower case, - and . made _)
  --description TEXT  one line for project() and the README
  --holder NAME       copyright holder (default: git config user.name)
EOF
}

die() {
    echo "new-project.sh: $*" >&2
    exit 1
}

here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
# shellcheck source=template.conf
. "$here/template.conf"

owner="" repo="" name="" description="" holder="" out=""
while [ $# -gt 0 ]; do
    case "$1" in
        --owner | --repo | --name | --description | --holder)
            [ $# -ge 2 ] || die "$1 needs a value"
            case "$1" in
                --owner) owner=$2 ;;
                --repo) repo=$2 ;;
                --name) name=$2 ;;
                --description) description=$2 ;;
                --holder) holder=$2 ;;
            esac
            shift 2
            ;;
        -h | --help) usage; exit 0 ;;
        -*) usage >&2; exit 2 ;;
        *) [ -z "$out" ] || { usage >&2; exit 2; }; out=$1; shift ;;
    esac
done

[ -n "$out" ] || { usage >&2; exit 2; }
[ -n "$owner" ] || die "--owner is required: the GitHub user or organisation"
[ -n "$repo" ] || repo=$(basename "$out")
[ -n "$name" ] || name=$(printf '%s' "$repo" | tr 'A-Z.-' 'a-z__')
[ -n "$holder" ] || holder=$(git config user.name || true)
[ -n "$holder" ] || die "--holder is required: git config user.name is not set"
# One plain line: CMake, Doxygen and Markdown each read quotes and \ their way.
description=$(printf '%s' "$description" | tr -d '\r\n\\' | tr '";' "',")

[[ $name =~ ^[a-z][a-z0-9_]*$ ]] ||
    die "'$name' is not a usable name: lower case letters, digits and _, starting with a letter (--name)"
# CI makes a project with a 32-character name, so every line has room for one.
[ ${#name} -le 32 ] || die "'$name' is longer than 32 characters (--name)"
# CMake's own targets, this project's, the dependencies' packages, C++ keywords.
for word in all clean help install package package_source test edit_cache \
    rebuild_cache docs coverage consumer harness benchmark gtest gmock tracy cpm std \
    alignas alignof and and_eq asm auto bitand bitor bool break case catch char \
    char8_t char16_t char32_t class compl concept const consteval constexpr \
    constinit const_cast continue co_await co_return co_yield decltype default \
    delete do double dynamic_cast else enum explicit export extern false float for \
    friend goto if import inline int long module mutable namespace new noexcept not \
    not_eq nullptr operator or or_eq private protected public register \
    reinterpret_cast requires return short signed sizeof static static_assert \
    static_cast struct switch template this thread_local throw true try typedef \
    typeid typename union unsigned using virtual void volatile wchar_t while xor \
    xor_eq; do
    [ "$name" != "$word" ] || die "'$name' clashes with a CMake target, a package or a C++ keyword (--name)"
done

parent=$(cd "$(dirname "$out")" 2> /dev/null && pwd) || die "$(dirname "$out") does not exist"
out="$parent/$(basename "$out")"
case "$out/" in "$root"/*) die "write the project outside this checkout" ;; esac
if [ -e "$out" ] && [ -n "$(ls -A "$out")" ]; then
    die "$out is not empty"
fi
mkdir -p "$out"

owner_lower=$(printf '%s' "$owner" | tr 'A-Z' 'a-z')
template_owner_lower=$(printf '%s' "${template_repo%%/*}" | tr 'A-Z' 'a-z')
export NP_NAME_PATTERN="$name_pattern" NP_NAME="$name"
export NP_OLD_UPPER NP_UPPER
NP_OLD_UPPER=$(printf '%s' "$template_name" | tr 'a-z' 'A-Z')
NP_UPPER=$(printf '%s' "$name" | tr 'a-z' 'A-Z')
export NP_TEMPLATE_REPO="$template_repo" NP_SLUG="$owner/$repo" NP_REPO="$repo"
export NP_PAGES_OLD="$template_owner_lower.github.io/${template_repo#*/}"
export NP_PAGES_NEW="$owner_lower.github.io/$repo"
export NP_HOLDER_OLD="$template_holder" NP_HOLDER="$holder" NP_YEAR
NP_YEAR=$(date +%Y)

# Copies $1 to $2 with the template's repository, name and copyright replaced.
render() {
    perl -0777 -e '
        use strict;
        use warnings;
        my ($src, $dst) = @ARGV;
        my %e = %ENV;
        open(my $in, "<", $src) or die "$src: $!\n";
        my $text = <$in> // "";
        my $template_repo_name = (split m{/}, $e{NP_TEMPLATE_REPO})[1];
        $text =~ s{\Q$e{NP_TEMPLATE_REPO}\E}{$e{NP_SLUG}}g;
        $text =~ s{\Q$e{NP_PAGES_OLD}\E}{$e{NP_PAGES_NEW}}g;
        $text =~ s{\Q$template_repo_name\E}{$e{NP_REPO}}g;
        $text =~ s{\d{4}(?:-\d{4})? \Q$e{NP_HOLDER_OLD}\E}{$e{NP_YEAR} $e{NP_HOLDER}}g;
        $text =~ s{$e{NP_NAME_PATTERN}}{$e{NP_NAME}}g;
        $text =~ s{(?<![A-Za-z0-9])\Q$e{NP_OLD_UPPER}\E(?=_)}{$e{NP_UPPER}}g;
        open(my $o, ">", $dst) or die "$dst: $!\n";
        print $o $text;
        close($o) or die "$dst: $!\n";
    ' "$1" "$2"
}

renamed() {
    printf '%s' "$1" | perl -pe 's{$ENV{NP_NAME_PATTERN}}{$ENV{NP_NAME}}g'
}

# The first line of .github/new-project/files that matches decides; a file no
# line matches is rendered.
while IFS= read -r file; do
    [ -e "$root/$file" ] || continue
    verb=keep
    while read -r v pattern; do
        case "$v" in '' | '#'*) continue ;; esac
        # Unquoted on purpose: the pattern is a glob, and * matches / too.
        # shellcheck disable=SC2053
        if [[ $file == $pattern ]]; then
            verb=$v
            break
        fi
    done < "$here/files"
    case "$verb" in
        drop) ;;
        copy)
            mkdir -p "$out/$(dirname "$file")"
            cp "$root/$file" "$out/$file"
            ;;
        keep)
            case "$file" in
                .github/workflows/*)
                    die "$file is a workflow: list it as copy, a new project's first push cannot change one" ;;
            esac
            dst=$(renamed "$file")
            mkdir -p "$out/$(dirname "$dst")"
            render "$root/$file" "$out/$dst"
            ;;
        *) die ".github/new-project/files: unknown verb $verb" ;;
    esac
done < <(git -C "$root" ls-files --cached --others --exclude-standard)

# A first version, no release history, and this project's own description.
NP_DESCRIPTION=${description:-$default_description} \
    NP_TEMPLATE_DESCRIPTION="$template_description" \
    NP_URL="https://github.com/$owner/$repo" \
    perl -0777 -pi -e '
        my $d = $ENV{NP_DESCRIPTION};
        $d =~ s/\$/\\\$/g;
        s/"\Q$ENV{NP_TEMPLATE_DESCRIPTION}\E"/"$d"/
            or die "CMakeLists.txt: no DESCRIPTION \"$ENV{NP_TEMPLATE_DESCRIPTION}\"\n";
        s/^(\s*VERSION )\d+\.\d+\.\d+( # x-release-please-version)$/${1}0.1.0$2/m
            or die "CMakeLists.txt: no VERSION line marked x-release-please-version\n";
        s/HOMEPAGE_URL ""/HOMEPAGE_URL "$ENV{NP_URL}"/;
    ' "$out/CMakeLists.txt"
perl -pi -e 's/"\.": "[^"]*"/".": "0.0.0"/' "$out/.release-please-manifest.json"
perl -ni -e 'print unless /"bootstrap-sha"/' "$out/release-please-config.json"
NP_DESCRIPTION="$description" NP_TEMPLATE_URL="https://github.com/$template_repo" \
    perl -0777 -pi -e '
        my $intro = $ENV{NP_DESCRIPTION} eq "" ? "" : "$ENV{NP_DESCRIPTION}\n\n";
        my ($name) = $ENV{NP_TEMPLATE_URL} =~ m{([^/]+)$};
        $intro .= "Started from [$name]($ENV{NP_TEMPLATE_URL}),\n"
            . "whose `example` branch builds a worked example on the same setup.\n\n";
        s/\A(# [^\n]*\n\n)/$1$intro/ or die "README.md: no title line\n";
    ' "$out/README.md"

# Whatever the rename missed, unless the new name is or looks like the old one.
if [ "$name" != "$template_name" ] &&
    printf '%s\n%s\n' "$name" "$repo" | NP_LEFTOVER="$leftover_pattern" perl -ne 'exit 1 if /$ENV{NP_LEFTOVER}/'; then
    leftovers=$(cd "$out" && find . -type f -print0 | sort -z |
        NP_LEFTOVER="$leftover_pattern" xargs -0 perl -ne '
            print "$ARGV:$.: $_" if /$ENV{NP_LEFTOVER}/
                && !($ARGV eq "./README.md" && /^Started from \[/);
            close ARGV if eof;
        ')
    [ -z "$leftovers" ] || die "the template is still named in:
$leftovers"
else
    echo "new-project.sh: '$name' looks like the template's name; skipped the leftover check" >&2
fi

cat <<EOF
Made $name in $out.
Next: cd $out && git init -b main && git add -A && git commit -m "Initial commit"
Then work through README.md, "Repository settings".
EOF
