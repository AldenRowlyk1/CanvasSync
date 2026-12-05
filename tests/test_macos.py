import sys
import unittest
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"macos"))
from canvas_sync import origin,safe

class Tests(unittest.TestCase):
    def test_origin(self):
        self.assertEqual(origin("https://school.instructure.com/"),"https://school.instructure.com")
        for bad in ("http://school.edu","https://school.edu/path","https://user@school.edu","https://school.edu:8443"):
            with self.assertRaises(ValueError):
                origin(bad)
    def test_filename(self):
        self.assertEqual(safe("a/b:c"),"a_b_c")
        self.assertLess(len(safe("x"*500+".pdf").encode()),200)
        self.assertTrue(safe("x"*500+".pdf").endswith(".pdf"))

if __name__=="__main__":
    unittest.main()
