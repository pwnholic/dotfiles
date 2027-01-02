import tempfile
import unittest
from datetime import UTC, datetime, timedelta
from pathlib import Path
from typing import override
from unittest.mock import MagicMock, patch

import foundations as f


class FoundationsTest(unittest.TestCase):
    clock: MagicMock

    @override
    def setUp(self) -> None:
        tmp = Path(self.enterContext(tempfile.TemporaryDirectory()))
        self.enterContext(patch.object(f.lab, 'DB', tmp / 'history.db'))
        self.enterContext(patch.object(f, 'SCREEN', tmp / 'screen.db'))
        self.enterContext(patch.object(f, 'CHECKS', tmp / 'course-checks.sqlite3'))
        self.clock = self.enterContext(patch.object(f.lab, 'now'))
        self.clock.return_value = datetime(2027, 1, 1, tzinfo=UTC)
        f.lab.initialize()

    def test_audit(self):
        course = 'zkp-foundations'
        ref = f.coverage(course)['required']
        self.assertEqual(f.lab.progress(course)['status'], 'not_planned')
        f.lab.plan(course, ref)
        self.assertEqual(f.coverage(course)['independent_count'], 0)
        concept = 'claim-and-witness'
        def verdict():
            return f.coverage(course)['evidence'][concept]
        f.lab.record(course, concept, 'one', {'application':2}, 'hint', 'example')
        self.assertEqual(verdict(), 'assisted')
        f.lab.record(course, concept, 'two', {'reasoning':2,'application':2}, 'independent', 'example')
        self.assertEqual(verdict(), 'meaning-not-demonstrated')
        f.lab.record(course, concept, 'three', {'foundation':2,'transfer':2}, 'independent', 'contrast')
        self.assertEqual(verdict(), 'independent')
        self.clock.return_value += timedelta(days=1)
        f.lab.record(course, concept, 'four', {'retention':2}, 'independent', 'verbal')
        self.assertEqual(f.coverage(course)['transfer_and_delay_count'], 1)
        f.lab.record(course, concept, 'five', {'foundation':0}, 'independent', 'contrast', 'concept')
        self.assertEqual(verdict(), 'repair')
        self.assertEqual(f.coverage(course)['evidence']['prover-and-verifier'], 'blocked')

    def test_missing_dependency(self):
        f.lab.plan('logic', {'p':[], 'q':[]})
        result = f.coverage('logic', {'p':[], 'q':['p'], 'r':['q']})
        self.assertEqual(result['missing_edges'], {'q':['p']})
        self.assertEqual(result['evidence'], {'p':'untested','q':'blocked','r':'missing'})
        for bad in [{'p':['p']},{'p':['missing']},{}]:
            with self.assertRaises(ValueError):
                f.coverage('logic',bad)

    def test_multiple_disciplines(self):
        check = f.checkpoint
        self.assertEqual(f.coverage('music')['status'], 'not_planned')
        for course in ('music', 'history'):
            f.lab.plan(course, {'pattern': [], 'context': ['pattern']})
            self.assertEqual(f.coverage(course)['scope'], 'saved-plan-only')
        first = check('music', 'intro', {'pattern':'application', 'context':'transfer'}, 'demonstrate')
        alternate = check('history', 'intro', {'pattern':'critique'}, 'interpret')
        self.assertNotEqual(first['ticket'], alternate['ticket'])
        with self.assertRaises(ValueError):
            check('music', 'intro', ticket=alternate['ticket'], mark=2, support='independent')
        with self.assertRaises(ValueError):
            check('music', 'intro', {'pattern':'foundation'}, 'explain')
        self.assertEqual(check('music', 'intro'), first)
        self.assertEqual(check('music', 'advanced')['status'], 'not_started')
        second = check('music', 'intro', ticket=first['ticket'], mark=0, support='independent')
        self.assertEqual(second['concept'], 'context')
        self.assertEqual(check('music', 'intro', ticket=first['ticket'], mark=0,
                               support='independent')['status'], 'already-recorded')
        check('music', 'intro', ticket=second['ticket'], mark=2, support='hint')
        self.assertEqual(check('music', 'intro')['status'], 'practice-required')
        self.clock.return_value += timedelta(minutes=1)
        f.lab.record('music','pattern','beat',{'application':2},'hint','example')
        self.assertEqual(check('music', 'intro')['concepts'], ['context'])
        f.lab.record('music','context','accent',{'transfer':1},'prompt','example')
        for stage in ('post', 'delayed'):
            item = check('music', 'intro')
            self.assertEqual(item['stage'], stage)
            self.assertEqual(check('music', 'intro')['ticket'], item['ticket'])
            for _ in range(2):
                item = check('music', 'intro', ticket=item['ticket'], mark=2, support='independent')
            self.assertEqual(item['status'], 'stop-after-form')
            self.assertEqual(item['matched_count'], 1)
            if stage == 'post':
                self.clock.return_value += timedelta(hours=23)
                self.assertEqual(check('music', 'intro')['status'], 'wait')
                self.clock.return_value += timedelta(hours=1)
        self.assertEqual(check('music', 'intro')['matched_points'], {'baseline':0,'post':2,'delayed':2})
        self.assertEqual(check('history', 'intro'), alternate)
        self.assertEqual(f.coverage('music')['independent_count'], 0)

    def test_no_matched_evidence(self):
        f.lab.plan('biology', {'classification': []})
        with self.assertRaises(ValueError):
            f.checkpoint('biology', 'intro', {'unplanned':'recall'}, 'explain')
        for phase in ('baseline', 'post'):
            if phase == 'post':
                self.clock.return_value += timedelta(minutes=1)
                f.lab.record('biology','classification','groups',{'foundation':1},'hint','example')
            item = f.checkpoint('biology', 'intro', {'classification':'foundation'}, 'explain')
            f.checkpoint('biology', 'intro', ticket=item['ticket'], mark=2, support='hint')
        summary = f.checkpoint('biology', 'intro')
        self.assertEqual(summary['matched_count'], 0)
        self.assertIsNone(summary['matched_points']['post'])

    def test_delayed_help_does_not_rewrite_immediate_gain(self):
        f.lab.plan('writing', {'tone': []})
        f.lab.record('writing','tone','past',{'reasoning':2},'independent','verbal')
        item = f.checkpoint('writing','letters',{'tone':'application'},'write')
        f.checkpoint('writing','letters',ticket=item['ticket'],mark=0,support='independent')
        self.assertEqual(f.checkpoint('writing','letters')['status'], 'practice-required')
        self.clock.return_value += timedelta(minutes=5)
        f.lab.record('writing','tone','revision',{'application':1},'hint','verbal')
        item = f.checkpoint('writing','letters')
        immediate = f.checkpoint('writing','letters',ticket=item['ticket'],mark=2,support='independent')
        self.clock.return_value += timedelta(days=1)
        late = f.checkpoint('writing','letters')
        final = f.checkpoint('writing','letters',ticket=late['ticket'],mark=2,support='hint')
        self.assertEqual(final['matched_count'], 0)
        self.assertEqual(final['immediate'], immediate['immediate'])
        self.assertEqual(final['immediate']['matched_points'], {'baseline':0,'post':2})

    def test_misrouted_grade_cannot_be_saved_as_practice(self):
        f.lab.plan('writing', {'brevity': [], 'tone': []})
        item = f.checkpoint('writing', 'concision', {'brevity':'application'}, 'write')
        wrong = f.lab.record('writing','brevity','first',{'application':0},'independent','verbal')
        self.assertFalse(wrong['saved'])
        self.assertEqual(wrong['targets'][0]['ticket'], item['ticket'])
        self.assertEqual(f.lab.progress('writing','brevity')['profile']['attempts'], 0)
        self.assertTrue(f.lab.record('writing','tone','one',{'reasoning':2},'independent','verbal')['saved'])
        result = f.checkpoint('writing','concision',ticket=item['ticket'],mark=0,support='independent')
        self.assertEqual(result['recorded']['stage'], 'baseline')
        self.assertEqual(result['recorded']['mark'], 0)
        pending = f.checkpoint('writing','concision')
        self.assertEqual(pending['status'], 'practice-required')
        self.assertEqual(pending['concepts'], ['brevity'])
        self.clock.return_value += timedelta(minutes=1)
        self.assertTrue(f.lab.record('writing','brevity','practice',{'application':2},'hint','verbal')['saved'])
        self.assertEqual(f.checkpoint('writing','concision')['stage'], 'post')

    def test_mixed_deadlines_and_duplicate_conflict(self):
        f.lab.plan('music', {'tone': [], 'beat': []})
        def check(**args):
            return f.checkpoint('music', 'intro', **args)
        def grade(item, mark=2):
            return check(ticket=item['ticket'], mark=mark, support='independent')
        item = check(blueprint={'tone':'application', 'beat':'application'}, task='demonstrate')
        grade(grade(item))
        with self.assertRaises(ValueError):
            grade(item, 0)
        self.assertEqual(grade(item)['status'], 'already-recorded')
        self.clock.return_value += timedelta(minutes=10)
        for concept in ['tone','beat']:
            f.lab.record('music',concept,'practice',{'application':1},'hint','example')
        grade(grade(check()))
        self.clock.return_value += timedelta(hours=20)
        f.lab.record('music','beat','refresher',{'application':2},'independent','example')
        self.clock.return_value += timedelta(hours=4)
        wait = grade(check())
        self.assertEqual(wait['recorded']['concept'], 'tone')
        self.assertEqual(wait['status'], 'wait')
        self.assertEqual(wait['eligible_utc'], (self.clock.return_value+timedelta(hours=20)).isoformat())
        self.clock.return_value += timedelta(hours=20)
        self.assertEqual(check()['concept'], 'beat')
        self.assertEqual(grade(check())['matched_count'], 2)

    def test_numeric_submit_cannot_bypass_pending_checkpoint(self):
        f.lab.plan('math', {'ratio': []})
        task = f.lab.challenge('math','ratio','fraction')
        item = f.checkpoint('math','unit',{'ratio':'application'},'solve')
        with self.assertRaises(ValueError):
            f.lab.challenge('math','ratio','fraction')
        result = f.lab.submit(task['ticket'], 3, 'independent')
        self.assertEqual(result['status'], 'checkpoint-pending')
        self.assertNotIn('correct', result)
        self.assertEqual(f.lab.progress('math')['profile']['attempts'], 0)
        with self.assertRaises(ValueError):
            f.lab.record('math','ratio',item['ticket'],{'application':2},'independent','example',separate_practice=True)

    def test_checkpoint(self):
        check = f.zkp_checkpoint
        with self.assertRaises(ValueError):
            check('post-1',1)
        item = check()
        self.assertNotIn('expected', item)
        self.assertEqual(check('baseline-1',1)['item_id'], 'baseline-2')
        self.assertEqual(check('baseline-1',2)['status'], 'already-recorded')
        check('baseline-2',1,True)
        check('baseline-3',3)
        prior = check('baseline-4',1)['completed']['baseline']
        self.assertEqual(prior['correct'],3)
        self.assertEqual(prior['assisted'],1)
        self.assertEqual(prior['review'],['claim-and-witness','completeness'])
        for i,n in enumerate([1,3,2,3],1):
            check(f'post-{i}',n)
        self.clock.return_value += timedelta(hours=23,minutes=59)
        self.assertEqual(check('delayed-1',3)['status'],'wait')
        self.clock.return_value += timedelta(minutes=1)
        self.assertEqual(check()['item_id'],'delayed-1')
        for i,n in enumerate([3,2,1,2],1):
            check(f'delayed-{i}',n)
        report = check()
        self.assertEqual(report['status'],'complete')
        self.assertEqual(report['completed']['delayed']['correct'],4)
        self.assertEqual(f.lab.progress('zkp-foundations')['status'],'not_planned')
