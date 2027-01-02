"""Course-scoped learning audits, parallel assessments and an optional legacy screen."""
import json
import os
import secrets
import sqlite3
import sys
from contextlib import closing
from datetime import datetime, timedelta
from graphlib import CycleError, TopologicalSorter
from pathlib import Path
from typing import Annotated, Literal, NotRequired, TypedDict

from pydantic import Field

# The MCP launcher uses isolated Python (-I); import only our private sibling.
ROOT = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT))
import learning as lab

REFERENCE = {
    'claim-and-witness': [],
    'prover-and-verifier': ['claim-and-witness'],
    'conditional-probability': [],
    'completeness': ['prover-and-verifier'],
    'soundness': ['prover-and-verifier', 'conditional-probability'],
    'verifier-view': ['prover-and-verifier'],
    'simulation': ['verifier-view', 'conditional-probability'],
    'knowledge-vs-truth': ['soundness', 'claim-and-witness'],
    'unseen-case': ['simulation', 'knowledge-vs-truth', 'completeness'],
}


@lab.app.tool()
def coverage(course: lab.Slug, required: dict[lab.Slug, list[lab.Slug]] | None = None) -> dict:
    """Audit any subject. Pass a reference map to detect omissions, or omit it to audit only the saved plan. Never infer curriculum completeness from a plan alone."""
    scope = 'provided-reference'
    if required is None:
        with lab.database() as db:
            required = lab.graph(db, course)
        scope = 'saved-plan-only'
        if not required and course == 'zkp-foundations':
            required = REFERENCE
            scope = 'introductory-example'
        if not required:
            return {'status': 'not_planned', 'course': course}
    if not required or len(required) > lab.MAX_NODES:
        raise ValueError('Supply a reference map with 1-60 concepts.')
    for parents in required.values():
        if len(parents) > 8 or len(set(parents)) != len(parents) or not set(parents) <= required.keys():
            raise ValueError('Use up to eight distinct declared parents per concept.')
    try:
        order = list(TopologicalSorter(required).static_order())
    except CycleError as exc:
        raise ValueError('Reference contains a cycle.') from exc
    clock = lab.now()
    status = {}
    missing_edges = {}
    due = []
    qualified = set()
    durable = set()
    with lab.database() as db:
        nodes = lab.graph(db, course)
        # Respect additional local prerequisites even if the reference omits them.
        local_ready = set()
        profiles = {}
        for node in TopologicalSorter(nodes).static_order():
            profile = lab.analyze(lab.history(db, course, node), clock)
            profiles[node] = profile
            if profile['ready_for_dependents'] and set(nodes[node]) <= local_ready:
                local_ready.add(node)
        for node in order:
            if node not in nodes:
                status[node] = 'missing'
                continue
            profile = profiles[node]
            gaps = sorted(set(required[node]) - set(nodes[node]))
            if gaps:
                missing_edges[node] = gaps
            if profile['due']:
                due.append(node)
            scores = profile['independent_scores']
            if gaps or not set(required[node]) <= qualified or not set(nodes[node]) <= local_ready:
                status[node] = 'blocked'
            elif node not in local_ready:
                partial = 'meaning-not-demonstrated' if 'foundation' in profile['missing_requirements'] else 'partial'
                status[node] = {'unseen':'untested', 'assisted':'assisted', 'repair':'repair'}.get(profile['state'], partial)
            else:
                qualified.add(node)
                status[node] = 'independent'
                if profile['state'] == 'retained' and scores.get('transfer') == 2:
                    status[node] = 'transfer-and-delay-observed'
                    durable.add(node)
    first_gap = next((n for n in order if n not in qualified), None)
    return {'scope': scope, 'required': required, 'total': len(order), 'independent_count': len(qualified),
            'transfer_and_delay_count': len(durable), 'evidence': status, 'missing_edges': missing_edges,
            'due': due, 'first_gap': first_gap, 'outside_reference': sorted(nodes.keys() - required.keys())}


# A blueprint fixes the concept, assessed dimension and task type, not a
# particular question. Scores are kept separate from native mastery evidence.
CHECKS = ROOT / 'course-checks.sqlite3'
STAGES = ('baseline', 'post', 'delayed')
Criterion = Literal['foundation', 'recall', 'reasoning', 'application', 'debugging', 'transfer', 'critique']
Task = Literal['explain', 'solve', 'demonstrate', 'interpret', 'write', 'design', 'diagnose', 'defend']


class UnitState(TypedDict):
    blueprint: dict[str, Criterion]
    task: Task
    items: list[dict[str, str]]
    used: list[str]
    scores: dict[str, list[tuple[int, str]]]
    ticket: NotRequired[str]
    eligible_utc: NotRequired[str]
    baseline_at: NotRequired[str]


def _summary(state: UnitState) -> dict[str, object]:
    size = len(state['items'])
    results = {}
    for stage in STAGES:
        rows = state['scores'].get(stage, [])
        if len(rows) != size:
            break
        results[stage] = {
            'total': size,
            'independent': sum(help_level == 'independent' for _, help_level in rows),
            'review': [state['items'][i]['concept'] for i, (mark, level) in enumerate(rows)
                       if mark < 2 or level != 'independent'],
        }
    # Keep immediate gains comparable even when a later item needed help.
    def compare(stages: tuple[str, ...]) -> dict[str, object]:
        scores = state['scores']
        matched = [i for i in range(size)
                   if all(scores[s][i][1] == 'independent' for s in stages)]
        return {
            'matched_count': len(matched),
            'matched_max': 2 * len(matched),
            'matched_points': {
                s: sum(scores[s][i][0] for i in matched) if matched else None for s in stages
            },
        }
    report: dict[str, object] = {'completed': results}
    if 'post' in results:
        report.update(compare(tuple(results)))
        report['immediate'] = compare(('baseline', 'post'))
    return report


def _eligible(history: sqlite3.Connection, course: str, state: UnitState, index: int) -> datetime:
    """Delay each item from the later of the posttest and its last practice."""
    concept = state['items'][index]['concept']
    last = history.execute(
        'SELECT recorded FROM attempts WHERE course=? AND concept=? ORDER BY rowid DESC LIMIT 1',
        (course, concept)).fetchone()
    if 'eligible_utc' not in state:
        raise ValueError('Missing posttest completion time; cannot verify delay.')
    deadline = datetime.fromisoformat(state['eligible_utc'])
    if last:
        deadline = max(deadline, datetime.fromisoformat(last[0]) + timedelta(days=1))
    return deadline


@lab.app.tool()
def checkpoint(course: lab.Slug, unit: lab.Slug,
               blueprint: dict[lab.Slug, Criterion] | None = None, task: Task | None = None,
               ticket: lab.Slug | None = None, mark: lab.Mark | None = None,
               support: lab.Help | None = None) -> dict:
    """Grade baseline, post and delayed answers HERE, never via record. Submit course, unit, ticket, mark (0/1/2) and support only. Resume with course and unit alone. To start, add a blueprint of 1-8 planned concepts mapped to dimensions and one task. Tutor ratings only; never send raw answers."""
    if (blueprint is None) != (task is None):
        raise ValueError('Supply both blueprint and task when starting a unit.')
    if any(v is not None for v in (ticket, mark, support)):
        if None in (ticket, mark, support) or blueprint is not None:
            raise ValueError('Grade separately using ticket, mark and support together.')
    with lab.database() as db:
        nodes = lab.graph(db, course)
    if not nodes:
        return {'status': 'not_planned', 'course': course}
    if blueprint is not None and (not 1 <= len(blueprint) <= 8 or not blueprint.keys() <= nodes.keys()):
        raise ValueError('Select 1-8 concepts from this course plan.')
    key = (course, unit)
    # Both record and checkpoint acquire the progress write lock first, so
    # opening a ticket cannot race a practice insert in the other database.
    with lab.database(True) as history, closing(sqlite3.connect(CHECKS, timeout=3)) as db, db:
        db.execute('BEGIN IMMEDIATE')
        db.execute('''CREATE TABLE IF NOT EXISTS units(
            course TEXT, unit TEXT, state TEXT NOT NULL, PRIMARY KEY(course,unit))''')
        row = db.execute('SELECT state FROM units WHERE course=? AND unit=?', key).fetchone()
        if row:
            state: UnitState = json.loads(row[0])
            if blueprint is not None and (state['blueprint'] != blueprint or state['task'] != task):
                raise ValueError('Unit already has a fixed blueprint. Choose a new unit slug.')
        elif blueprint is None or task is None:
            return {'status': 'not_started', 'course': course, 'unit': unit}
        else:
            state = {'blueprint': blueprint, 'task': task, 'scores': {}, 'used': [],
                     'items': [{'concept': n, 'dimension': d} for n, d in blueprint.items()]}
        clock = lab.now()
        size = len(state['items'])
        if ticket and ticket in state['used']:
            stage_index, item_index = divmod(state['used'].index(ticket), size)
            previous = state['scores'][STAGES[stage_index]][item_index]
            if tuple(previous) != (mark, support):
                raise ValueError('This ticket was already graded with different evidence.')
            return {'status': 'already-recorded', **_summary(state)}
        stage = next((s for s in STAGES if len(state['scores'].get(s, [])) < size), None)
        if stage is None:
            return {'status': 'complete', **_summary(state)}
        if stage == 'post' and 'post' not in state['scores'] and 'baseline_at' in state:
            pending = [name for name in state['blueprint'] if not history.execute(
                'SELECT 1 FROM attempts WHERE course=? AND concept=? AND recorded>? LIMIT 1',
                (course, name, state['baseline_at'])).fetchone()]
            if pending:
                return {'status': 'practice-required', 'concepts': pending,
                        'requirement': 'One actual practice attempt per listed concept after baseline. Assisted practice counts. No passing grade required.',
                        **_summary(state)}
        if stage == 'delayed':
            eligible = _eligible(history, course, state, len(state['scores'].get(stage, [])))
            if clock < eligible:
                return {'status': 'wait', 'eligible_utc': eligible.isoformat(), **_summary(state)}
        scores = state['scores'].setdefault(stage, [])
        issue_ticket = 'ticket' not in state
        if ticket is not None and mark is not None and support is not None:
            if ticket != state.get('ticket'):
                raise ValueError('Ticket does not match the active course, unit and item.')
            scores.append((mark, support))
            state['used'].append(state.pop('ticket'))
        if len(scores) == size:
            result: dict[str, object] = {'status': 'stop-after-form', 'stage': stage, **_summary(state)}
            if stage == 'baseline':
                state['baseline_at'] = clock.isoformat()
            if stage == 'post':
                state['eligible_utc'] = (clock + timedelta(days=1)).isoformat()
                result['eligible_utc'] = state['eligible_utc']
        elif stage == 'delayed' and ticket is not None and clock < (
                deadline := _eligible(history, course, state, len(scores))):
            result = {'status': 'wait', 'eligible_utc': deadline.isoformat(), **_summary(state)}
        else:
            if 'ticket' not in state:
                state['ticket'] = 'item-' + secrets.token_hex(12)
            result = {'status': 'target', 'stage': stage, 'task': state['task'],
                      'ticket_scope': 'Internal grading reference only. Never show the ticket to the learner.',
                      'ticket': state['ticket'], 'number': len(scores)+1, 'total': size,
                      **state['items'][len(scores)], **_summary(state)}
        if ticket is not None:
            result['recorded'] = {'course': course, 'unit': unit, 'stage': stage,
                                  'concept': state['items'][len(scores)-1]['concept'],
                                  'mark': mark, 'support': support}
        if issue_ticket or ticket is not None:
            db.execute('''INSERT INTO units VALUES(?,?,?) ON CONFLICT(course,unit)
                          DO UPDATE SET state=excluded.state''', (*key, json.dumps(state)))
        return result


# Parallel forms test recognition, not the ability to construct a formal proof.
# The ordinal of the correct choice is never returned before the learner answers.
FORMS = {
    'baseline': [
        ('A person proves they meet an age threshold using a private signed document. What is the public claim?', ['The entire document', 'The age threshold is met', 'The exact birth date'], 2),
        ('Honest parties with valid evidence repeatedly fail on true statements. Which guarantee is in question?', ['Completeness', 'Soundness', 'Zero knowledge'], 1),
        ('A verifier accepts every statement without checking. Which guarantee fails when false claims exist?', ['Completeness', 'Confidentiality of the file', 'Soundness'], 3),
        ('An eligibility check hides the name but discloses a private address not implied by eligibility. What follows?', ['The address is extra leakage', 'It is zero knowledge because the name is hidden', 'Acceptance proves no disclosure'], 1),
    ],
    'post': [
        ('The public claim says a puzzle has a valid solution. Which could be its private witness?', ['A valid completed solution', 'The public puzzle alone', 'The verifier name'], 1),
        ('A system always rejects, including valid proofs for true claims. Which property fails?', ['Zero knowledge', 'Soundness', 'Completeness'], 3),
        ('Why require a low probability that any dishonest prover can convince an honest verifier of a false claim?', ['To hide the witness', 'To provide soundness', 'To guarantee short proofs'], 2),
        ('A ticket proof conceals the full ticket. What further evidence supports zero knowledge under a stated verifier model?', ['The messages are short', 'The verifier accepts once', 'The verifier view can be simulated without the witness from the allowed inputs'], 3),
    ],
    'delayed': [
        ('A supplier proves its product qualifies without revealing a recipe. What is the public statement?', ['The recipe', 'The private manufacturing record', 'The product meets the stated rule'], 3),
        ('Valid certificates almost always convince an honest checker when both parties follow the rules. What does this illustrate?', ['Soundness', 'Completeness', 'Knowledge extraction'], 2),
        ('A gate admits invalid membership claims with certainty. Which requirement has failed?', ['Soundness', 'Completeness', 'Randomness of the witness'], 1),
        ('A proof reveals a private salary digit not implied by the public income threshold. Is hiding the other digits sufficient for zero knowledge?', ['Yes, most digits are hidden', 'No, that digit leaks extra information', 'Yes, if the proof is short'], 2),
    ],
}
LABELS = ['claim-and-witness', 'completeness', 'soundness', 'zero-knowledge']
SCREEN = ROOT / 'zkp-screen.sqlite3'


@lab.app.tool()
def zkp_checkpoint(item_id: lab.Slug | None = None, choice: Annotated[int, Field(ge=1, le=3)] | None = None,
                   assisted: bool = False) -> dict:
    """Legacy fixed ZKP questions only if explicitly requested. All courses normally use checkpoint. Submit actual learner choices only; stop after each form."""
    if (choice is None) != (item_id is None) or (choice is not None and choice not in (1, 2, 3)):
        raise ValueError('Supply both item_id and a choice from 1 to 3, or neither.')
    with closing(sqlite3.connect(SCREEN, timeout=3)) as db, db:
        db.execute('BEGIN IMMEDIATE')
        db.execute('CREATE TABLE IF NOT EXISTS marks(item TEXT PRIMARY KEY, correct INTEGER, assisted INTEGER, recorded TEXT)')
        marks = {r[0]: r[1:] for r in db.execute('SELECT * FROM marks')}
        clock = lab.now()
        def summary():
            result = {}
            for name, items in FORMS.items():
                ids = [f'{name}-{i+1}' for i in range(len(items))]
                if not all(k in marks for k in ids):
                    continue
                result[name] = {'correct': sum(marks[k][0] for k in ids), 'total': len(items),
                                'assisted': sum(marks[k][1] for k in ids),
                                'review': [LABELS[i] for i,k in enumerate(ids) if not marks[k][0] or marks[k][1]]}
            return result
        if item_id in marks:
            return {'status': 'already-recorded', 'completed': summary()}
        for stage, items in FORMS.items():
            if stage == 'delayed':
                ready = datetime.fromisoformat(marks[f"post-{len(FORMS['post'])}"][2]) + timedelta(days=1)
                if clock < ready:
                    return {'status':'wait', 'eligible_utc': ready.isoformat(), 'completed': summary()}
            for i, (question, options, expected) in enumerate(items, 1):
                key = f'{stage}-{i}'
                if key in marks:
                    continue
                if item_id is None:
                    return {'status':'question', 'item_id':key, 'stage':stage, 'question':question,
                            'choices': dict(enumerate(options, 1)), 'completed':summary()}
                if key != item_id:
                    raise ValueError('Out-of-order item. Request the current item first.')
                marks[key] = (int(choice == expected), int(assisted), clock.isoformat())
                db.execute('INSERT INTO marks VALUES (?,?,?,?)', (key, *marks[key]))
                if i == len(items):
                    return {'status':'stop-after-form', 'completed':summary(),
                            'note':'Recognition only. Do not infer mastery. Baseline precedes teaching; post precedes delayed recall.'}
                item_id = None
        return {'status':'complete', 'completed':summary()}


if __name__ == '__main__':
    os.umask(0o077)
    lab.initialize()
    lab.app.run(transport='stdio')
