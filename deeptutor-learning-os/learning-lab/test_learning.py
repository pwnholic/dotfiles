import json
import shutil
import sys
import tempfile
import unittest
from datetime import UTC, datetime, timedelta
from pathlib import Path
from typing import override
from unittest.mock import MagicMock, patch

from mcp import ClientSession
from mcp.client.stdio import StdioServerParameters, stdio_client
from mcp.types import TextContent

import learning as lab


class LearningTest(unittest.TestCase):
    clock: MagicMock

    @override
    def setUp(self) -> None:
        root = self.enterContext(tempfile.TemporaryDirectory())
        self.enterContext(patch.object(lab, 'DB', Path(root) / 'test.db'))
        self.clock = self.enterContext(patch.object(lab, 'now'))
        self.clock.return_value = datetime(2027, 1, 1, tzinfo=UTC)
        lab.initialize()
        lab.plan('math', {'a': [], 'b': ['a'], 'c': ['b']})

    def attempt(self, name: str, **marks: lab.Mark):
        tested = {key: marks[key] for key in lab.WEIGHTS if key in marks}
        return lab.record('math', 'a', name, tested, 'independent', 'equation')['evidence']

    def test_graph_rollback_and_isolation(self):
        for bad in [{'x': ['y'], 'y': ['x']}, {'x': ['missing']}, {'a': ['c']}]:
            with self.assertRaises(ValueError):
                lab.plan('math', bad)
        self.assertEqual(set(lab.progress('math')['states']), {'a', 'b', 'c'})
        self.assertEqual(lab.progress('music')['status'], 'not_planned')
        self.assertEqual(lab.plan('math', {'a': []})['added'], 0)

    def test_evidence_and_duplicate(self):
        args = ('math', 'a', 'first', {'application': 2}, 'hint', 'diagram')
        state = lab.record(*args)['evidence']
        self.assertEqual(state['next_support'], 'prompt')
        self.assertIsNone(state['observed_score_pct'])
        self.assertTrue(lab.record(*args)['duplicate'])
        with self.assertRaises(ValueError):
            self.attempt('first', application=2)
        state = self.attempt('second', reasoning=2, recall=1)
        self.assertEqual(state['attempts'], 2)
        self.assertEqual((state['observed_weight_pct'], state['observed_score_pct']), (25, 80))
        self.assertIn('application', state['untested'])
        self.assertFalse(state['ready_for_dependents'])

    def test_repair_relocks_descendants(self):
        self.attempt('first', reasoning=2, transfer=2)
        self.assertEqual(lab.progress('math')['suggested_next'], 'a')
        self.attempt('meaning', foundation=2)
        lab.record('math', 'b', 'second', {'foundation': 2, 'reasoning': 2, 'application': 2}, 'independent', 'project')
        self.assertEqual(lab.progress('math')['suggested_next'], 'c')
        for key in ['third', 'fourth']:
            lab.record('math', 'a', key, {'foundation': 0}, 'independent', 'example', 'concept')
        state = self.attempt('fifth', recall=2)
        self.assertEqual(state['error_counts']['concept'], 2)
        self.assertEqual(state['needs_recheck'], ['foundation'])
        self.assertEqual(lab.progress('math')['prerequisite_gaps'], {'b': ['a'], 'c': ['b']})
        self.attempt('sixth', foundation=2)
        self.assertEqual(lab.progress('math')['suggested_next'], 'c')

    def test_retention_and_time(self):
        with self.assertRaises(ValueError):
            self.attempt('no-prior', retention=2)
        self.attempt('first', reasoning=2, application=2)
        self.clock.return_value += timedelta(hours=23)
        with self.assertRaises(ValueError):
            self.attempt('too-soon', retention=2)
        self.clock.return_value += timedelta(hours=1)
        self.assertEqual(lab.progress('math')['review_due'], ['a'])
        with self.assertRaises(ValueError):
            lab.record('math','a','hinted',{'retention':2},'hint','example')
        for delay in [7, 30, 30]:
            state = self.attempt('review-' + self.clock.return_value.date().isoformat(), retention=2)
            self.clock.return_value += timedelta(days=delay)
            self.assertEqual(state['review_at'], self.clock.return_value.isoformat())
        self.assertFalse(self.attempt('lost', retention=0)['ready_for_dependents'])

    def test_practice_postpones_due_review(self):
        self.attempt('learn', foundation=2, reasoning=2, application=2)
        self.clock.return_value += timedelta(hours=25)
        self.assertEqual(lab.progress('math')['review_due'], ['a'])
        self.attempt('practice', recall=2)
        self.assertEqual(lab.progress('math')['review_due'], [])
        self.clock.return_value += timedelta(days=1)
        self.assertTrue(lab.progress('math')['profile']['retention_eligible'])

    def test_assisted_retry_replaces_current_evidence(self):
        self.attempt('before', reasoning=2, foundation=2, application=2)
        self.assertIn('a', lab.progress('math')['transfer_pending'])
        state = lab.record('math', 'a', 'after', {'reasoning': 2}, 'hint', 'example')['evidence']
        self.assertFalse(state['ready_for_dependents'])
        self.assertNotIn('reasoning', state['independent_scores'])
        self.assertNotIn('reasoning', state['never_assessed'])
        self.assertIn('reasoning', state['needs_recheck'])
        self.assertIn('critique', state['never_assessed'])
        self.assertEqual(state['observed_weight_pct'], 30)
        self.assertEqual(state['independent_attempts'], 1)
        self.assertTrue(self.attempt('again', reasoning=2)['ready_for_dependents'])

    def test_early_review_does_not_skip_scheduled_interval(self):
        self.attempt('day-zero', foundation=2, reasoning=2, application=2)
        self.clock.return_value += timedelta(days=1)
        first = self.attempt('day-one', retention=2)
        self.clock.return_value += timedelta(days=1)
        early = self.attempt('day-two', retention=2)
        self.assertEqual(first['review_at'], early['review_at'])

    def test_transfer_is_suggested_after_complete_plan(self):
        lab.plan('art', {'line': []})
        lab.record('art','line','draw',{'foundation':2,'reasoning':2,'application':2},'independent','example')
        self.assertEqual(lab.progress('art')['suggested_next'], 'line')
        lab.record('art','line','adapt',{'transfer':2},'independent','project')
        self.assertIsNone(lab.progress('art')['suggested_next'])

    def test_independent_checks(self):
        for kind, expected in [('fraction', 3), ('derivative', 23), ('dot-product', 18), ('slope', 3)]:
            with patch.object(lab.secrets,'randbelow',return_value=1):
                task = lab.challenge('math', 'a', kind)
            self.assertNotIn('expected', task)
            result = lab.submit(task['ticket'], expected, 'independent')
            # 2*3*3 + 3 = 21, deliberately submit a wrong derivative.
            self.assertEqual(result['correct'], kind != 'derivative')
            with self.assertRaises(ValueError):
                lab.submit(task['ticket'], expected, 'independent')
        task = lab.challenge('math', 'a', 'slope')
        self.clock.return_value += timedelta(hours=1)
        with self.assertRaises(ValueError):
            lab.submit(task['ticket'], 4, 'independent')
        self.assertEqual(lab.progress('math', 'a')['profile']['attempts'], 4)


class TransportTest(unittest.IsolatedAsyncioTestCase):
    async def test_reopen_via_stdio(self):
        with tempfile.TemporaryDirectory() as directory:
            script = shutil.copyfile(Path(__file__).with_name('learning.py'), Path(directory) / 'learning.py')
            server = StdioServerParameters(command=sys.executable, args=['-I', '-B', str(script)])
            for reopening in (False, True):
                async with stdio_client(server) as streams, ClientSession(*streams) as client:
                    await client.initialize()

                    async def call(name, invalid=False, /, **args):
                        result = await client.call_tool(name, args)
                        self.assertEqual(result.isError, invalid, result.content)
                        if invalid:
                            return {}
                        block, = result.content
                        assert isinstance(block, TextContent)
                        return json.loads(block.text)

                    if reopening:
                        report = await call('progress', course='math')
                        self.assertEqual(report['suggested_next'], 'slope')
                        self.assertEqual(report['profile']['attempts'], 1)
                        self.assertEqual(report['states']['ratio'], 'independent')
                        continue
                    await call('plan', True, course='bad/data', prerequisites={'a': []})
                    await call('plan', course='math', prerequisites={'ratio': [], 'slope': ['ratio']})
                    args = dict(course='math', concept='ratio', attempt_id='first',
                                support='independent', mode='equation')
                    await call('record', True, marks={'recall': 4}, **args)
                    await call('record', marks={'foundation': 2, 'reasoning': 2, 'application': 2}, **args)
                    task = await call('challenge', course='math', concept='slope', kind='slope')
                    self.assertNotIn('expected', task)
                    grade = await call('submit', ticket=task['ticket'], answer=0, support='independent')
                    self.assertFalse(grade['correct'])


if __name__ == '__main__':
    unittest.main()
