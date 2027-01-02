"""Private, single-learner DeepTutor extension. Stdio only, no external services."""
from collections import Counter, defaultdict
from contextlib import closing, contextmanager
from datetime import UTC, datetime, timedelta
from graphlib import CycleError, TopologicalSorter
import json
import os
from pathlib import Path
import re
import secrets
import sqlite3
from typing import Annotated, Literal

from mcp.server.fastmcp import FastMCP
from pydantic import Field

app = FastMCP('learning')
DB = Path(__file__).resolve().with_name('progress.sqlite3')
Slug = Annotated[str, Field(pattern=r'^[a-z][a-z0-9-]{0,47}$')]
Dimension = Literal['foundation', 'recall', 'reasoning', 'application', 'debugging', 'transfer', 'critique', 'retention']
Error = Literal['none', 'vocabulary', 'notation', 'concept', 'procedure', 'arithmetic', 'assumption', 'evidence', 'overload']
Mode = Literal['example', 'diagram', 'equation', 'trace', 'contrast', 'verbal', 'project']
Help = Literal['independent', 'prompt', 'hint', 'partial', 'demonstration']
Mark = Literal[0, 1, 2]
WEIGHTS = dict(foundation=15, recall=10, reasoning=15, application=15,
               debugging=10, transfer=15, critique=10, retention=10)
SUPPORT = ['independent', 'prompt', 'hint', 'partial', 'demonstration']
DAYS = (1, 7, 30)
MAX_NODES = 60


def now():
    return datetime.now(UTC)


@contextmanager
def database(write=False):
    with closing(sqlite3.connect(DB, timeout=3)) as conn, conn:
        conn.row_factory = sqlite3.Row
        conn.execute('PRAGMA foreign_keys=ON')
        conn.execute('BEGIN IMMEDIATE' if write else 'BEGIN')
        yield conn


def initialize():
    with database(True) as db:
        db.execute('''CREATE TABLE IF NOT EXISTS concepts(
          course TEXT, concept TEXT, requires TEXT NOT NULL, PRIMARY KEY(course,concept))''')
        db.execute('''CREATE TABLE IF NOT EXISTS attempts(
          course TEXT, concept TEXT, attempt_id TEXT, recorded TEXT NOT NULL,
          marks TEXT NOT NULL, support TEXT NOT NULL, error TEXT NOT NULL, mode TEXT NOT NULL,
          PRIMARY KEY(course,concept,attempt_id),
          FOREIGN KEY(course,concept) REFERENCES concepts(course,concept))''')
        db.execute('''CREATE TABLE IF NOT EXISTS checks(
          ticket TEXT PRIMARY KEY, course TEXT, concept TEXT, expected INTEGER, opened TEXT,
          FOREIGN KEY(course,concept) REFERENCES concepts(course,concept))''')


def graph(db, course):
    return {r['concept']: json.loads(r['requires']) for r in db.execute(
        'SELECT concept,requires FROM concepts WHERE course=? ORDER BY rowid', (course,))}


@app.tool()
def plan(course: Slug, prerequisites: dict[Slug, list[Slug]]) -> dict:
    """Add concepts to an agreed course. Map short public topic slugs to direct prerequisite slugs, roots to []. Send only new nodes. No personal data. Existing dependencies cannot be overwritten."""
    with database(True) as db:
        nodes = graph(db, course)
        if not prerequisites or len(nodes.keys() | prerequisites.keys()) > MAX_NODES:
            raise ValueError('Supply a nonempty map, at most 60 concepts per course.')
        additions = []
        for name, parents in prerequisites.items():
            if len(parents) > 8 or len(set(parents)) != len(parents):
                raise ValueError('At most eight distinct prerequisites per concept.')
            if name in nodes and set(nodes[name]) != set(parents):
                raise ValueError('Existing dependencies differ. Add a more specific concept instead.')
            if name not in nodes:
                nodes[name] = parents
                additions.append((course, name, json.dumps(parents)))
        if any(p not in nodes for parents in nodes.values() for p in parents):
            raise ValueError('Declare all prerequisites, including roots.')
        try:
            order = list(TopologicalSorter(nodes).static_order())
        except CycleError as exc:
            raise ValueError('Circular prerequisites are not allowed.') from exc
        db.executemany('INSERT INTO concepts VALUES(?,?,?)', additions)
        return {'added': len(additions), 'order': order}


def history(db, course, concept):
    return db.execute('''SELECT recorded, marks, support, error, mode FROM attempts
        WHERE course=? AND concept=? ORDER BY rowid''', (course, concept))


def analyze(rows, clock):
    # Only unassisted, assessed work is eligible for a competence score.
    scores, errors, formats = {}, Counter(), defaultdict(Counter)
    seen_dimensions = set()
    total = independent = streak = 0
    review = None
    due = None
    unresolved = set()
    next_help = 4
    phase = 'unseen'
    last = None
    for row in rows:
        when = datetime.fromisoformat(row['recorded'])
        marks = json.loads(row['marks'])
        seen_dimensions.update(marks)
        level = SUPPORT.index(row['support'])
        passed = min(marks.values()) == 2
        total += 1
        if row['error'] != 'none':
            errors[row['error']] += 1
        formats[row['mode']]['attempts'] += 1
        if level:
            # An assisted retry supersedes older evidence for the same dimensions.
            for dimension in marks:
                scores.pop(dimension, None)
        else:
            scores.update(marks)
            independent += 1
            formats[row['mode']]['independent_success'] += int(passed)
        # An unrelated success cannot repair a failed prerequisite or an assisted answer.
        for dimension, mark in marks.items():
            if level or mark < 2:
                unresolved.add(dimension)
            else:
                unresolved.discard(dimension)
        if not passed or level:
            phase = 'assisted' if passed else 'repair'
            streak = 0
            due = when + timedelta(days=1)
            next_help = max(0, level-1) if passed else min(4, level+1)
        else:
            # An early check cannot advance the schedule from a week to a month.
            scheduled_check = 'retention' in marks and due is not None and when >= due
            if scheduled_check:
                streak = min(streak+1, len(DAYS)-1)
            phase = 'retained' if streak else 'independent'
            if due is None or scheduled_check or next_help:
                due = when + timedelta(days=DAYS[streak])
            if unresolved:
                phase = 'repair'
            next_help = 0
        review = when
        last = {'support': row['support'], 'marks': marks, 'error': row['error'], 'mode': row['mode']}
    # A new attempt invalidates an immediate delayed-recall test, even when
    # the old review deadline has already passed.
    if review and due:
        due = max(due, review + timedelta(days=1))
    gates = []
    for dimension in ('foundation', 'reasoning'):
        if scores.get(dimension) != 2:
            gates.append(dimension)
    if max(scores.get('application', 0), scores.get('transfer', 0)) != 2:
        gates.append('application-or-transfer')
    coverage = sum(WEIGHTS[d] for d in scores)
    score = round(50*sum(mark*WEIGHTS[d] for d, mark in scores.items())/coverage, 1) if coverage else None
    return dict(state=phase, attempts=total, independent_attempts=independent,
                independent_scores=scores, untested=[d for d in WEIGHTS if d not in scores],
                never_assessed=[d for d in WEIGHTS if d not in seen_dimensions],
                observed_weight_pct=coverage, observed_score_pct=score,
                ready_for_dependents=not gates and not unresolved, missing_requirements=gates,
                needs_recheck=sorted(unresolved), last=last, error_counts=dict(errors), by_format=dict(formats),
                next_support=SUPPORT[next_help], due=bool(due and clock >= due),
                review_at=due.isoformat() if due else None,
                retention_eligible=bool(review and clock >= review + timedelta(days=1)))


def insert(db, course, concept, attempt_id, marks, support, error, mode, *, separate_practice=False):
    values = (course, concept, attempt_id)
    data = (json.dumps(marks, sort_keys=True), support, error, mode)
    prev = db.execute('SELECT marks,support,error,mode FROM attempts WHERE course=? AND concept=? AND attempt_id=?', values).fetchone()
    if prev:
        if tuple(prev) != data:
            raise ValueError('Attempt ID already used with different evidence.')
        return {'saved': False, 'duplicate': True}
    if concept not in graph(db, course):
        raise ValueError('Plan this concept first.')
    if not separate_practice:
        pending = pending_items(course, concept)
        if pending:
            return {'saved': False, 'status': 'checkpoint-pending', 'course': course,
                    'concept': concept, 'targets': pending,
                    'action': 'No practice grade saved. Match the learner response to its checkpoint before grading.'}
    clock = now()
    if 'retention' in marks:
        last = db.execute('SELECT recorded FROM attempts WHERE course=? AND concept=? ORDER BY rowid DESC LIMIT 1', (course, concept)).fetchone()
        if support != 'independent' or not last or clock < datetime.fromisoformat(last[0]) + timedelta(days=1):
            raise ValueError('Retention requires a new unassisted attempt at least 24 hours later.')
    db.execute('INSERT INTO attempts VALUES(?,?,?,?,?,?,?,?)', (*values, clock.isoformat(), *data))
    return {'saved': True, 'evidence': analyze(history(db, course, concept), clock)}


def pending_items(course: str, concept: str) -> list[dict]:
    """Look up open assessment targets without creating an assessment store."""
    path = DB.with_name('course-checks.sqlite3')
    if not path.exists():
        return []
    pending = []
    with closing(sqlite3.connect(path.as_uri() + '?mode=ro', uri=True, timeout=3)) as checks:
        if not checks.execute("SELECT 1 FROM sqlite_master WHERE type='table' AND name='units'").fetchone():
            return []
        for unit, raw in checks.execute('SELECT unit,state FROM units WHERE course=?', (course,)):
            state = json.loads(raw)
            if not state.get('ticket'):
                continue
            for stage, rows in state['scores'].items():
                if len(rows) < len(state['items']):
                    item = state['items'][len(rows)]
                    if item['concept'] == concept:
                        pending.append(dict(unit=unit, stage=stage, dimension=item['dimension'],
                                            ticket=state['ticket']))
    return pending


@app.tool()
def record(course: Slug, concept: Slug, attempt_id: Slug, marks: dict[Dimension, Mark],
           support: Help, mode: Mode, error: Error = 'none', separate_practice: bool = False) -> dict:
    """Ordinary practice ONLY. Never use for baseline, post or delayed checkpoint answers: grade via checkpoint with ticket. Unique attempt_id per item; 0 incorrect, 1 partial, 2 correct. Set separate_practice only for a distinct exercise while an assessment is pending. No raw work."""
    if not marks or attempt_id.startswith('check-') or re.fullmatch(r'item-[a-f0-9]{24}', attempt_id):
        raise ValueError('Provide tested dimensions and a non-reserved attempt ID.')
    if error != 'none' and min(marks.values()) == 2:
        raise ValueError('A fully correct attempt cannot have an error label.')
    with database(True) as db:
        return insert(db, course, concept, attempt_id, marks, support, error, mode,
                      separate_practice=separate_practice)


@app.tool()
def progress(course: Slug, concept: Slug | None = None) -> dict:
    """Read this course's current frontier and review queue. Supply a concept for its eight-dimension profile, format counts and errors. Percentages are partial evidence, not mastery."""
    with database() as db:
        nodes = graph(db, course)
        if not nodes:
            return {'status': 'not_planned'}
        if concept and concept not in nodes:
            raise ValueError('Unknown concept.')
        clock = now()
        states, blocked, ready, due, frontier = {}, {}, set(), [], []
        for name in TopologicalSorter(nodes).static_order():
            state = analyze(history(db, course, name), clock)
            states[name] = state
            missing = [p for p in nodes[name] if p not in ready]
            if missing:
                blocked[name] = missing
            elif state['ready_for_dependents']:
                ready.add(name)
            else:
                frontier.append(name)
            if state['due']:
                due.append(name)
        due.sort(key=lambda n: states[n]['review_at'])
        frontier.sort(key=lambda n: {'repair': 0, 'assisted': 1, 'independent': 2, 'retained': 2, 'unseen': 3}[states[n]['state']])
        transfer = [n for n in states if n in ready and states[n]['independent_scores'].get('transfer') != 2]
        order = [n for n in due if n not in blocked] + frontier + transfer
        focus = concept or (order[0] if order else None)
        return {'course': course, 'unblocked_to_study': frontier, 'prerequisite_gaps': blocked,
                'transfer_pending': transfer,
                'next_review': min((s['review_at'] for n,s in states.items() if n not in blocked and s['review_at']), default=None),
                'independent_prerequisites_met': sorted(ready),
                'review_due': due, 'suggested_next': order[0] if order else None,
                'states': {k: s['state'] for k,s in states.items()}, 'focus': focus,
                'requires': nodes.get(focus, []), 'profile': states.get(focus)}


@app.tool()
def challenge(course: Slug, concept: Slug, kind: Literal['fraction', 'slope', 'derivative', 'dot-product']) -> dict:
    """Open a blind numeric exam item. Present it untranslated mathematically, localize prose, give no hints. Grade only a learner-supplied integer via submit. Expires after one hour."""
    a, b, c, d = [secrets.randbelow(8)+2 for _ in range(4)]
    tasks = {'fraction': (f'What is 1/{a} of {a*b}?', b),
             'slope': (f'Find the slope through ({a},{b}) and ({a+c},{b+c*d}).', d),
             'derivative': (f'For f(x) = {a}x^2 + {b}x + {c}, find the derivative at x = {d}.', 2*a*d+b),
             'dot-product': (f'Find the dot product of ({a},{b}) and ({c},{d}).', a*c+b*d)}
    question, expected = tasks[kind]
    ticket = 'check-' + secrets.token_hex(10)
    with database(True) as db:
        if concept not in graph(db, course):
            raise ValueError('Plan this concept first.')
        if pending_items(course, concept):
            raise ValueError('Finish the open assessment before starting a numeric challenge.')
        clock = now()
        db.execute('DELETE FROM checks WHERE opened <= ?', ((clock-timedelta(hours=1)).isoformat(),))
        if db.execute('SELECT COUNT(*) FROM checks').fetchone()[0] >= 32:
            raise ValueError('Finish pending challenges first.')
        db.execute('INSERT INTO checks VALUES(?,?,?,?,?)', (ticket, course, concept, expected, clock.isoformat()))
    return {'ticket': ticket, 'question': question}


@app.tool()
def submit(ticket: Slug, answer: Annotated[int, Field(ge=-1000000, le=1000000)], support: Help) -> dict:
    """Check an actual learner integer once, recording application only. Never infer the answer or submit for the learner. The answer is not stored."""
    with database(True) as db:
        row = db.execute('SELECT * FROM checks WHERE ticket=?', (ticket,)).fetchone()
        if not row or now() >= datetime.fromisoformat(row['opened']) + timedelta(hours=1):
            raise ValueError('Invalid, used or expired ticket.')
        correct = answer == row['expected']
        result = insert(db, row['course'], row['concept'], ticket, {'application': 2 if correct else 0}, support, 'none', 'equation')
        if not result['saved']:
            return result
        db.execute('DELETE FROM checks WHERE ticket=?', (ticket,))
        return {'correct': correct, **result}


if __name__ == '__main__':
    os.umask(0o077)
    initialize()
    app.run(transport='stdio')
