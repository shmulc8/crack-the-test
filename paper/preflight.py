"""Check a built arXiv source bundle and prepare copyable metadata."""
import posixpath
import re
import sys
import tarfile
from pathlib import Path

HERE = Path(__file__).resolve().parent


def require(ok, message):
    if not ok:
        raise SystemExit(message)


def inspect_bundle(archive):
    root_files = {'main.tex', 'main.bbl', 'references.bib'}
    with tarfile.open(archive, 'r:gz') as bundle:
        names = set()
        files = {}
        for member in bundle:
            name = member.name
            require(member.isdir() or member.isfile(), f'nonregular member {name}')
            require(re.fullmatch(r'[a-zA-Z0-9_+.,=/\-]+', name)
                    and not name.startswith('/') and posixpath.normpath(name) == name
                    and '..' not in name.split('/'), f'invalid path {name}')
            require(name.casefold() not in names, f'duplicate name {name}')
            names.add(name.casefold())
            if member.isdir():
                continue
            if name == 'anc/calculations.pdf':
                require(bundle.extractfile(member).read(5) == b'%PDF-', 'invalid supplement')
                continue
            require(name in root_files or name == 'anc/calculations.tex' or (name.startswith('anc/') and not
                    name.endswith(('.tex', '.bib', '.bbl'))), f'unexpected file {name}')
            files[name] = bundle.extractfile(member).read().decode('utf-8')
    require('anc/calculations.pdf' in names, 'missing compiled supplement')
    for name in ('anc/calculations.tex', 'main.tex', 'references.bib', 'anc/check_matrices.py'):
        require(files[name] == (HERE / Path(name).name).read_text(), f'stale {name}')
    for name, data in files.items():
        if name.endswith('.md'):
            for link in re.findall(r'\]\(([^)]+)\)', data):
                if link.startswith(('http:', 'https:', '#')):
                    continue
                path = posixpath.normpath(posixpath.join(posixpath.dirname(name), link.split('#')[0]))
                require(path in files or any(k.startswith(path + '/') for k in files), f'broken link {name} -> {link}')
    source = files['main.tex']
    cited = {k.strip() for keys in re.findall(r'\\cite(?:\[[^]]*\])?\{([^}]+)\}', source)
             for k in keys.split(',')}
    items = re.findall(r'\\bibitem\{([^}]+)\}', files['main.bbl'])
    require(cited == set(items) and len(items) == len(cited), 'citation mismatch')
    print(f'{len(files)} source and proof files, {len(items)} matched references.')
    return source


def metadata(source, pages):
    title = re.search(r'\\title\{([^}]+)\}', source)[1].replace(r'\\', ' ')
    author = re.search(r'\\author\{([^\\}]+)', source)[1]
    require(f'pdftitle={{{title}}}' in source and f'pdfauthor={{{author}}}' in source,
            'PDF title or author mismatch')
    abstract = ' '.join(source.split(r'\begin{abstract}')[1].split(r'\end{abstract}')[0].split())
    # Keep the submission text readable without a math renderer.
    abstract = abstract.replace(r'\log_2', 'log_2').replace(r'\pi', 'pi').replace('$', '')
    require(0 < len(abstract) <= 1920 and abstract.isascii() and '\\' not in abstract,
            'check arXiv abstract length and formatting')
    return f"""Title
{title}

Authors
{author}

Abstract
{abstract}

Comments
{pages} pages. Includes a mathematical supplement, source code, certificates and verification instructions.

Suggested primary category
math.CO (Combinatorics)
"""


if __name__ == '__main__':
    archive, log, output = map(Path, sys.argv[1:])
    main = log.parent / 'main'
    extra = log.parent / 'anc' / 'calculations'
    for source, target in ((main, extra), (extra, main)):
        labels = dict(re.findall(r'\\newlabel\{([^}]+)\}\{\{([^}]+)\}', target.with_suffix('.aux').read_text()))
        refs = re.findall(r'\\external\{([^}]+)\}\{([^}]+)\}', source.with_suffix('.tex').read_text())
        require(refs, f'missing external references in {source.name}')
        for key, value in refs:
            require(labels.get(key) == value, f'{source.name}: {key} expected {value}, got {labels.get(key)}')
        print(f'{source.name}: {len(refs)} external references checked.')
    count = re.search(r'Output written on main\.pdf \((\d+) pages?', log.read_text())
    require(count, 'missing pdfLaTeX page count')
    output.write_text(metadata(inspect_bundle(archive), count[1]))
