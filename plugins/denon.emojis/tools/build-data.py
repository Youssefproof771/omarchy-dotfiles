#!/usr/bin/python3
"""Builds emoji-data.json for denon.emojis from the stock emojis.json.

Adds what the stock list lacks for Paper P5: a category per emoji (the stock
list keeps Unicode order, so groups start at known first members), a display
name (Python's Unicode names for single code points, else the "x: y" phrase
or first keyword) and a :shortcode: (the first underscore keyword, else the
first keyword that is not part of the name). Run again after an Omarchy
update changes the stock list:
  python3 tools/build-data.py
"""
import json, os, unicodedata

SRC = '/usr/share/omarchy/shell/plugins/emojis/emojis.json'
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'emoji-data.json')
# Unicode group order; Activities fold into Objects and Flags into Symbols.
STARTS = [('people', '\U0001F44B'), ('nature', '\U0001F435'), ('food', '\U0001F347'),
          ('travel', '\U0001F30D'), ('objects', '\U0001F383'), ('symbols', '\U0001F3E7')]

def strip(e):
    return e.replace('️', '')

def name_of(e, k):
    s = strip(e)
    if len(s) == 1:
        try:
            return unicodedata.name(s).lower()
        except ValueError:
            pass
    if ':' in k:
        head = k.split(':')[0].split()
        tail = k.split(':', 1)[1].strip()
        return (head[-1] if head else '') + ': ' + tail
    words = k.split()
    for w in words:
        if '_' in w:
            return w.replace('_', ' ')
    return k

def short_of(k, name):
    words = k.replace(':', ' ').split()
    for w in words:
        if '_' in w:
            return w
    nameset = set(name.replace(':', ' ').split())
    for w in words:
        if w not in nameset and w.isascii() and w.isalnum():
            return w
    return words[0] if words else ''

data = json.load(open(SRC))
idx = {strip(d['e']): i for i, d in enumerate(data)}
bounds = []
for cat, first in STARTS:
    i = idx.get(strip(first))
    if i is None:
        raise SystemExit('missing group start ' + cat)
    bounds.append((i, cat))
out = []
for i, d in enumerate(data):
    cat = 'smileys'
    for b, c in bounds:
        if i >= b:
            cat = c
    name = name_of(d['e'], d['k'])
    out.append({'e': d['e'], 'k': d['k'], 'c': cat, 'n': name[:1].upper() + name[1:], 's': short_of(d['k'], name)})
json.dump(out, open(OUT, 'w'), ensure_ascii=False, separators=(',', ':'))
print(len(out), 'emoji ->', os.path.normpath(OUT))
