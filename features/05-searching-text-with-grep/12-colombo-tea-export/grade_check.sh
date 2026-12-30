#!/bin/sh
# Searching text with grep · 12 · Colombo tea export desk, grading the catalogue, in portable sh
#
# Teaches:
#   - `awk` can count backwards from the weight when an estate name contains spaces
#   - `grep -x` matches the complete grade and `-c` counts those matches
#   - Several `-e` patterns accept any listed grade. Spaces on both sides keep the grade a complete field.
#   - `grep -v` leaves out Dust. A status of 1 from `grep -q` means no matches.
set -eu

workdir=$(mktemp -d "${TMPDIR:-/tmp}/ceylon-tea-desk.XXXXXX")
trap 'rm -rf -- "$workdir"' EXIT
cd -- "$workdir"

cat > catalogue.txt <<'CAT'
lot-88 Nuwara Eliya BOP 1.2t
lot-89 Uva BOPF 0.8t
lot-90 Dimbula FBOP 1.5t
lot-91 Uva BOP 2.0t
lot-92 Ruhuna Dust 0.4t
lot-93 Nuwara Eliya OP 0.9t
lot-94 Dimbula BOP 1.1t
CAT

# region: grades
# focus: $(NF - 1)
# Estate names may contain spaces. The grade always precedes the weight.
awk '{print $(NF - 1)}' catalogue.txt > grades.txt
# endregion: grades

# region: whole-line-grade
# focus: grep -x
echo "== grade BOP as a whole line (not BOPF):"
count=$(grep -x -c BOP grades.txt)
if [ "$count" -eq 1 ]; then echo "1 lot"; else echo "$count lots"; fi
# endregion: whole-line-grade

# region: fixed-or
# focus: grep -F -e
echo "== orthodox leaf grades for the London buyer:"
grep -F -e ' BOP ' -e ' FBOP ' -e ' OP ' catalogue.txt
# endregion: fixed-or

# region: invert-dust
# focus: grep -v Dust
echo "== catalogue without Dust (broken leaf stays):"
grep -v Dust catalogue.txt
# endregion: invert-dust

# region: no-match-status
# focus: grep -q
if grep -q Silver catalogue.txt; then
  echo "unexpected Silver tips in the catalogue"
else
  status=$?
  [ "$status" -eq 1 ] || exit "$status"
  echo "no Silver tips today; status 1 handled with if grep -q"
fi
# endregion: no-match-status
