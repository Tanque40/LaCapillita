"""Reproduce las cifras de la comparativa a partir de las trazas incluidas."""
import json
import math
from pathlib import Path

ROOT = Path(__file__).parent
BROWSERS = ('chrome', 'safari', 'firefox')


def read_trace(path):
    data = json.loads(path.read_text())
    assert not data['errors'], data['errors']
    assert data['size'] == [1280, 720]
    assert data['locale'] == data['language']
    marks = data['marks']
    assert [k for k, name, t in marks if name == 'won'] == [1, 2, 3]
    assert marks[-1][:2] == [5, 'reset']
    assert [k for k, name, t in marks if name == 'lost'] == [4]
    assert [k for k, name, t in marks if name == 'ready'] == [1, 2, 3, 4, 5]
    assert data['damage'] > 0
    start = next(t for k, name, t in marks if name == 'start')
    assert not any(start <= t <= marks[-1][2] for t, _ in data['hidden'])
    third_win = next(t for k, name, t in marks if k == 3 and name == 'won')
    assert not any(start <= t <= third_win for t in data['links'])
    frames = data['frames']
    events = {}
    for label in ['view1', 'light0', 'light1', 'light2', 'door', 'cross', 'ten']:
        intervals = []
        for (trial, name, a), (_, _, b) in zip(marks, marks[1:]):
            if name != label:
                continue
            times = [x-y for x, y in zip(frames[1:], frames) if a <= x < b]
            intervals.append(round(max(times), 2))
        assert len(intervals) == (1 if label == 'ten' else 3)
        events[label] = intervals
    draws = sorted(data['drawUs'])
    assert 6000000 <= sum(draws) < 7000000
    return {
        'language': data['language'], 'browser': data['browser'],
        'load': None if any(t <= marks[0][2] for t, _ in data['hidden']) else round(marks[0][2]),
        'links': sum(t >= start for t in data['links']),
        'fps': round(1000000*len(draws)/sum(draws), 2),
        'p95': round(draws[math.ceil(len(draws)*0.95)-1]/1000, 2),
        'max': round(draws[-1]/1000, 2),
        'over33': sum(t > 100000/3 for t in draws),
        **events
    }


def check_controls(sessions):
    events = [event for d in sessions for event, _ in d['events']]
    assert 'sound' in events
    assert any(state == 'running' for d in sessions for state, _ in d['audio'])
    for active in [True, False]:
        assert any(isinstance(e, list) and e[0] == 'fullscreenchange' and e[2] == active
                   for e in events)
    # Una recaptura exige haber ocultado la pestaña, vuelto y hecho clic.
    for d in sessions:
        hidden = False
        for t, flag in d['hidden']:
            if flag:
                hidden = True
            elif hidden:
                clicks = [x for e, x in d['events'] if e == 'click' and x > t]
                if clicks and any(e == ['pointerlockchange', True, False] and x >= clicks[0]
                                  for e, x in d['events']):
                    return
    raise AssertionError('Missing pointer lock after tab switch')


if __name__ == '__main__':
    controls = json.loads((ROOT / 'controls.json').read_text())
    for browser in BROWSERS:
        check_controls([d for d in controls if d['browser'] == browser])
        count = duration = 0
        for language in ('es', 'en'):
            path = ROOT / f'{browser}-{language}.json'
            result = read_trace(path)
            assert (result['browser'], result['language']) == (browser, language)
            draws = json.loads(path.read_text())['drawUs']
            count += len(draws)
            duration += sum(draws)
            print(json.dumps(result))
        print(browser, round(1000000 * count / duration, 1), 'FPS')
