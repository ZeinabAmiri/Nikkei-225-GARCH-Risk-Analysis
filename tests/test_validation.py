import sys
import unittest
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'scripts'))
from validate_report import kupiec_lr, check

class QRMTests(unittest.TestCase):
    def test_exact_coverage(self):
        self.assertAlmostEqual(kupiec_lr(100,5,.05),0,places=9)
    def test_excess_violations(self):
        self.assertGreater(kupiec_lr(2931,45,.01),0)
    def test_input_validation(self):
        with self.assertRaises(ValueError):
            kupiec_lr(0,0,.01)
    def test_reproduce_report_summaries(self):
        self.assertTrue(check())

if __name__=='__main__':
    unittest.main()
