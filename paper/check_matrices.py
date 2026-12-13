"""Compare the displayed matrices with the exact inputs to the verifiers."""
from pathlib import Path
import re

root = Path(__file__).resolve().parent
if root.name == 'anc':
    path = root / 'certificates'
    text = (root.parent / 'main.tex').read_text()
else:
    path = root.parent / 'matrices'
    text = (root / 'main.tex').read_text()

text += '\n' + (root / 'supplement.md').read_text()

for name in ('M14_le_8', 'M17_le_9', 'beta_Q15_le_9', 'beta_Q18_le_10',
             'beta_Q24_le_13', 'beta_Q26_le_14', 'beta_Q29_le_15'):
    rows = [line.strip() for line in (path / f'{name}.txt').read_text().splitlines()
            if line.strip() and not line.startswith('#')]
    if name.startswith('M'):
        displayed = re.findall(r'\\texttt\{([01]{%d})\}' % len(rows[0]), text)
    else:
        displayed = re.findall(r'^[+-]{%d}$' % len(rows[0]), text, re.MULTILINE)
    if not rows or displayed != rows:
        raise SystemExit(f'{name}: printed rows differ from {path}')
finite = root / 'finite' if root.name == 'anc' else root.parent / 'experiments/finite-bounds'
for name in ('ternary_5x11', 'ternary_6x14'):
    rows = (finite / f'{name}.txt').read_text().splitlines()
    displayed = re.findall(r'^[+0-]{%d}$' % len(rows[0]), text, re.MULTILINE)
    if rows != displayed:
        raise SystemExit(f'{name}: printed rows differ from {finite}')
print('All nine matrices in the paper and supplement match the verifier inputs.')
