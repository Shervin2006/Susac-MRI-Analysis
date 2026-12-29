"""Independent check of the fixed example. Run from repository root with Python 3."""
import csv
from pathlib import Path
from math import isclose

def read(file):
    with Path(file).open() as stream:
        return list(csv.DictReader(stream))

groups = {r['group']:r for r in read('data/diagnostic.csv')}
for key, expected in [('susac', (15,3,2)),('comparison',(4,20,16))]:
    assert tuple(int(groups[key][k]) for k in ('central','other_only','none')) == expected
people = {}
for row in read('data/events.csv'):
    people.setdefault(row['id'], []).append(row)
first = [min(visits,key=lambda r:int(r['visit'])) for visits in people.values()]
for certain, expected in [(False,(12,10,4)),(True,(9,8,3))]:
    sample = [r for r in first if not certain or r['uncertain']=='0']
    known = [r for r in sample if r['change']!='unknown']
    assert (len(sample),len(known),sum(r['change']!='worse' for r in known)) == expected
if Path('results/diagnostic.csv').exists():
    for row, target in zip(read('results/diagnostic.csv'),[(.90,.40,1.5),(.75,.90,7.5)],strict=True):
        assert all(isclose(float(row[k]),v) for k,v in zip(('sensitivity','specificity','LR_positive'),target))
    for row, target in zip(read('results/recurrence.csv'),[(.4,4/12,.5),(.375,3/9,4/9)],strict=True):
        assert all(isclose(float(row[k]),v) for k,v in zip(('proportion','lower_bound','upper_bound'),target))
    print('R output values checked.')
print('Synthetic inputs checked.')
