"""Comprueba los controles de arranque y las fuentes de sonido de cada partida."""
import json
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parent
OPAQUE = ['Script error.', '', 0, 0]


def check_startup(rows):
    assert [row['step'] for row in rows] == list(range(7))
    assert [row['name'] for row in rows] == [
        'blank', 'audio', 'engine', 'play', 'meter', 'play', 'blank'
    ]
    # Exigir dos controles independientes. Nunca descartar un error extra,
    # una excepción identificable o una serie que solo falla con el juego.
    baseline = rows[0]['errors']
    assert baseline in ([], [OPAQUE]), baseline
    for row in rows:
        assert row['errors'] == baseline, row
        times = dict(row['events'])
        assert times['ready'] < 30000
        if row['name'] == 'audio':
            assert 'worklet' in times
    return bool(baseline)


def check_audio(data, baseline=False):
    assert 'failure' not in data, data.get('failure')
    assert data.get('states') == ['running'], 'Medición incompleta o audio suspendido'
    assert data['contexts'] == 1
    events = data['events']
    assert events[-1][:2] == [5, 'end']
    assert [i for i, phase, _ in events if phase == 'ready'] == [1, 2, 3, 4, 5]
    if data['errors']:
        assert baseline and len(data['errors']) == 1
        message, file, line, time = data['errors'][0]
        assert [message, file, line] == OPAQUE[:3] and time < events[0][2]
    assert len(data['sources']) == 12
    peaks = []
    for i, outcome in enumerate(['lost', 'won', 'lost', 'won'], 1):
        phases = {name: t for n, name, t in events if n == i}
        assert phases['fire'] < phases['bell'] < phases[outcome] < phases['restart']
        sources = [s for s in data['sources'] if s[0] == i]
        # Duraciones en ms del impacto en muro, la escopeta y la campana.
        assert sorted((s[1], s[2]) for s in sources) == [
            ('bell', 3600), ('fire', 760), ('fire', 1150)
        ], sources
        ready = next(t for n, name, t in events if n == i+1 and name == 'ready')
        for _, name, _, start, end in sources:
            assert phases[name] <= start < end <= ready
        silence = [v for n, name, _, v in data['levels'] if n == i+1 and name == 'ready']
        assert len(silence) >= 4 and max(silence) == 0, silence
        peaks.append([max(v for n, name, _, v in data['levels'] if n == i and name == phase)
                      for phase in ('fire', 'bell')])
    for values in zip(*peaks):
        assert min(values) > 0 and max(values) <= 1.1 * min(values), values
    return peaks


if __name__ == '__main__':
    for source in sys.argv[1:] or ['normal', 'private']:
        path = Path(source)
        if path.is_dir():
            rows = [json.loads(f.read_text()) for f in sorted(path.glob('start-*.json'))]
            last = max(path.glob('audio-*.json'))
            audio = json.loads(last.read_text())
        else:
            case = json.loads((ROOT / (source + '.json')).read_text())
            rows, audio = case['startup'], case['audio']
        baseline = check_startup(rows)
        print(source, 'Aviso también en controles' if baseline else 'Arranques limpios')
        peaks = check_audio(audio, baseline)
        print('Cuatro reinicios sin duplicación. Picos × 100000', peaks)
