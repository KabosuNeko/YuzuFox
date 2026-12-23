#!/usr/bin/env python3
"""Self-check for the config parsers: python3 scripts/test_checks.py (no network)."""

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import check_firefox as cf


def errors(function, *args):
    cf.ERRORS.clear()
    function(*args)
    return len(cf.ERRORS)


assert cf.parse_prefs('pref("a", "x, y", locked);\npref("b", 1);\n', "pref", "t") == [("a", "t", "string"), ("b", "t", "int")]
assert errors(cf.parse_prefs, 'pref("a", ture);\npref("b", 1)\n', "pref", "t") == 2
assert errors(cf.parse_prefs, 'pref("a", 1);\npref("a", 2);\n', "pref", "t") == 1

SOURCES = {
    "version": "1",
    "all.js": 'pref("js.int", 5);\n',
    "firefox.js": 'pref("js.locked", false, locked);\n',
    "StaticPrefList.yaml": "- name: y.bool\n  type: RelaxedAtomicBool\n  value: true\n- name: y.float\n  type: float\n  value: 1.0\n",
}
assert cf.pref_types(SOURCES) == {"js.int": "int", "js.locked": "bool", "y.bool": "bool", "y.float": "string"}
assert errors(cf.check_prefs, [("js.int", "t", "int"), ("y.float", "t", "string")], SOURCES, SOURCES, {}) == 0
assert errors(cf.check_prefs, [("js.int", "t", "string"), ("gone", "t", "int")], SOURCES, SOURCES, {}) == 2
print("OK")
