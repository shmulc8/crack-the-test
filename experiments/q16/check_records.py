#!/usr/bin/env python3
"""Exercise fail-closed handling of incomplete or altered proof records."""
from pathlib import Path
from tempfile import TemporaryDirectory
from reproduce import records, parse_part, source_id, verify_run, assemble


def rejected(function, *args):
    try:
        function(*args)
    except (ValueError, FileNotFoundError):
        return
    raise ValueError('corrupted control was accepted')


def main():
    parts = records()
    rejected(parse_part, 0, parts[1])
    rejected(parse_part, 0, parts[0].replace('found=0', 'found=1', 1))
    rejected(parse_part, 0, parts[0][:-20])
    rejected(parse_part, 0, parts[0].replace('extensions=0', 'extensions=1', 1))
    with TemporaryDirectory() as tmp:
        directory = Path(tmp)
        rejected(verify_run, directory, parts)
        for i, part in enumerate(parts):
            (directory/f'part-{i:02d}.txt').write_text('sources='+source_id()+'\n'+part)
        verify_run(directory, parts)
        p = directory/'part-35.txt'
        p.write_bytes((directory/'part-34.txt').read_bytes())
        rejected(assemble, directory)
        p.write_text(parts[35])
        rejected(verify_run, directory, parts)
        rejected(assemble, directory)
    print('Missing, misnumbered, nonzero and stale records rejected.')


if __name__ == '__main__':
    main()
