#!/usr/bin/env python3
"""Réduction de codebase, en lecture seule : mesure des lignes et candidats sans appelant.

  reduction.py mesurer <dépôt> [--seuil 500]
      Lignes non vides par zone, production et tests séparés (tests Rust inline
      après `#[cfg(test)]` comptés en tests), fichiers de production au-delà du seuil.
  reduction.py candidats <dépôt> [--json fichier]
      Symboles de production sans appelant d'après l'index CodeGraph (`codegraph init`
      ou `sync` d'abord), puis verdict par recherche textuelle (`git grep -w`).

Rien n'est modifié : ni le code, ni l'index.
"""
import argparse, collections, json, os, re, sqlite3, subprocess, sys

EXT = re.compile(r'\.(ts|tsx|js|jsx|mjs|cjs|rs|py|astro|vue|svelte)$')
TEST = re.compile(r'(^|/)([^/]*tests?[^/]*|__tests__|spec)/|\.(test|spec)\.[a-z]+$|_test\.(rs|py)$|(^|/)test_[^/]+\.py$')
KINDS = ('function', 'method', 'class', 'component', 'constant', 'interface',
         'type_alias', 'variable', 'struct', 'enum', 'trait')
EXCLUS = {'constructor', 'new', 'main', 'default'}


def git(root, *args):
    return subprocess.run(['git', '-C', root, *args], capture_output=True, text=True).stdout


def debut_tests(root, f, cache={}):
    """Première ligne `#[cfg(test)]` d'un fichier Rust (tests inline), sinon l'infini."""
    if f not in cache:
        cache[f] = float('inf')
        if f.endswith('.rs') and os.path.exists(os.path.join(root, f)):
            for i, l in enumerate(open(os.path.join(root, f), encoding='utf-8', errors='ignore'), 1):
                if l.strip().startswith('#[cfg(test)]'):
                    cache[f] = i
                    break
    return cache[f]


def mesurer(root, seuil):
    tot, zones, gros = collections.Counter(), collections.Counter(), []
    for f in git(root, 'ls-files').split('\n'):
        p = os.path.join(root, f)
        if not EXT.search(f) or f.endswith('.d.ts') or not os.path.isfile(p):
            continue
        lignes = open(p, encoding='utf-8', errors='ignore').read().split('\n')
        coupe = min(debut_tests(root, f) - 1, len(lignes))
        prod = 0 if TEST.search(f) else sum(1 for l in lignes[:coupe] if l.strip())
        tests = sum(1 for l in lignes if l.strip()) - prod
        tot['prod'] += prod
        tot['tests'] += tests
        zones['/'.join(f.split('/')[:-1][:2]) or '.'] += prod
        if prod > seuil:
            gros.append((prod, f))
    print(f"production {tot['prod']}  tests {tot['tests']}")
    print('zones :')
    for z, n in zones.most_common(12):
        print(f'  {n:7} {z}')
    print(f'fichiers de production au-delà de {seuil} lignes :')
    for n, f in sorted(gros, reverse=True):
        print(f'  {n:7} {f}')


def candidats(root, sortie):
    db = os.path.join(root, '.codegraph', 'codegraph.db')
    if not os.path.exists(db):
        sys.exit("index absent : lancer `codegraph init` dans le dépôt")
    c = sqlite3.connect(f'file:{db}?mode=ro', uri=True)
    noeuds = {r[0]: r[1:] for r in c.execute(
        f"select id, kind, name, file_path, start_line, end_line from nodes where kind in {KINDS}")}
    appelants = collections.defaultdict(list)
    for src, cible, fsrc in c.execute(
            "select e.source, e.target, s.file_path from edges e join nodes s on s.id = e.source "
            "where e.kind != 'contains'"):
        if cible in noeuds and src != cible:
            appelants[cible].append(fsrc)
    res = []
    for nid, (kind, nom, f, a, b) in noeuds.items():
        if TEST.search(f) or a > debut_tests(root, f) or nom in EXCLUS:
            continue
        users = appelants[nid]
        if any(not TEST.search(u) for u in users):
            continue
        occ = sum(int(l.rsplit(':', 1)[1]) for l in git(root, 'grep', '-w', '-c', '--', nom).splitlines())
        verdict = 'tests_seulement' if users else ('mort_probable' if occ <= 1 else 'a_verifier')
        res.append(dict(verdict=verdict, kind=kind, nom=nom, fichier=f, ligne=a, lignes=b - a + 1, occurrences=occ))
    res.sort(key=lambda d: (d['verdict'], d['fichier'], d['ligne']))
    print(collections.Counter(d['verdict'] for d in res))
    for d in res:
        if d['verdict'] != 'a_verifier':
            print(f"{d['verdict']:16} {d['kind']:10} {d['nom']}  {d['fichier']}:{d['ligne']} ({d['lignes']} l.)")
    if sortie:
        json.dump(res, open(sortie, 'w'), ensure_ascii=False, indent=1)


if __name__ == '__main__':
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sp = ap.add_subparsers(dest='cmd', required=True)
    m = sp.add_parser('mesurer'); m.add_argument('depot'); m.add_argument('--seuil', type=int, default=500)
    k = sp.add_parser('candidats'); k.add_argument('depot'); k.add_argument('--json')
    a = ap.parse_args()
    mesurer(a.depot, a.seuil) if a.cmd == 'mesurer' else candidats(a.depot, a.json)
