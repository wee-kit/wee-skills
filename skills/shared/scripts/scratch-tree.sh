#!/usr/bin/env bash
# Makes a folder outside the repository that holds the repository's tree, and prints its path.

usage() {
  cat <<'USAGE'
Usage: scratch-tree.sh [--at <commit> | --working-tree] [--link <path>]... [--copy <path>]...

Run it inside the repository. It makes a new folder outside the repository, puts the tree into
it and prints the folder's path. Delete the folder when you are done: rm -rf <folder>.

  (no option)        the tree of HEAD
  --at <commit>      the tree of that commit, such as the commit a diff starts at
  --working-tree     the files as they are now, with changes that are not committed
  --link <path>      also link this path, which git does not track and a run only reads,
                     such as installed dependencies
  --copy <path>      also copy this path, which git does not track and a run writes to,
                     such as a build cache

Paths are seen from the repository's root. After a --copy, every tracked file in the folder
gets the current time, so that a build tool that compares times builds it again and does not
run what the cache holds.
USAGE
}

fail() {
  echo "scratch-tree: $1" >&2
  exit "${2:-64}"
}

commit="HEAD"
working_tree=0
linked_paths=()
copied_paths=()
while [ $# -gt 0 ]; do
  case "$1" in
    --at)
      [ $# -ge 2 ] || fail "--at needs a commit"
      commit="$2"
      shift 2
      ;;
    --working-tree)
      working_tree=1
      shift
      ;;
    --link)
      [ $# -ge 2 ] || fail "--link needs a path"
      linked_paths+=("$2")
      shift 2
      ;;
    --copy)
      [ $# -ge 2 ] || fail "--copy needs a path"
      copied_paths+=("$2")
      shift 2
      ;;
    -h | --help)
      usage
      exit 0
      ;;
    *)
      fail "unknown argument: $1 (see --help)"
      ;;
  esac
done

repository_root="$(git rev-parse --show-toplevel 2>/dev/null)" || fail "run this inside a git repository"
if [ "$working_tree" -eq 0 ]; then
  git -C "$repository_root" rev-parse --verify --quiet "$commit^{commit}" >/dev/null || fail "no such commit: $commit"
fi

scratch_folder="$(mktemp -d "${TMPDIR:-/tmp}/scratch-tree.XXXXXX")" || fail "cannot make a folder" 70
scratch_folder="$(cd "$scratch_folder" && pwd -P)"
case "$scratch_folder/" in
  "$(cd "$repository_root" && pwd -P)"/*)
    rmdir "$scratch_folder"
    fail "the temporary folder is inside the repository: set TMPDIR to a folder outside it"
    ;;
esac

remove_and_fail() {
  rm -rf "$scratch_folder"
  fail "$1" 70
}

# Prints the tracked files, and with --working-tree also the new ones that git does not ignore,
# each followed by a NUL. A file that was deleted and not committed is left out.
list_files() {
  if [ "$working_tree" -eq 1 ]; then
    git -C "$repository_root" ls-files -z --cached --others --exclude-standard |
      while IFS= read -r -d '' path; do
        if [ -e "$repository_root/$path" ] || [ -L "$repository_root/$path" ]; then
          printf '%s\0' "$path"
        fi
      done
  else
    git -C "$repository_root" ls-tree -r -z --name-only "$commit"
  fi
}

if [ "$working_tree" -eq 1 ]; then
  (cd "$repository_root" && list_files | tar --null -T - -cf -) | tar -xf - -C "$scratch_folder" ||
    remove_and_fail "cannot copy the working tree"
else
  git -C "$repository_root" archive "$commit" | tar -xf - -C "$scratch_folder" ||
    remove_and_fail "cannot copy the tree of $commit"
fi

for path in ${linked_paths[@]+"${linked_paths[@]}"}; do
  [ -e "$repository_root/$path" ] || remove_and_fail "no such path to link: $path"
  mkdir -p "$(dirname "$scratch_folder/$path")"
  ln -s "$repository_root/$path" "$scratch_folder/$path" || remove_and_fail "cannot link $path"
done

for path in ${copied_paths[@]+"${copied_paths[@]}"}; do
  [ -e "$repository_root/$path" ] || remove_and_fail "no such path to copy: $path"
  mkdir -p "$(dirname "$scratch_folder/$path")"
  cp -R -p "$repository_root/$path" "$scratch_folder/$path" || remove_and_fail "cannot copy $path"
done

if [ "${#copied_paths[@]}" -gt 0 ]; then
  (cd "$scratch_folder" && list_files | xargs -0 touch -c) || remove_and_fail "cannot set the files' times"
fi

echo "$scratch_folder"
