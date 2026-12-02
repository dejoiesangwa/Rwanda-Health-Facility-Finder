import unittest
from decimal import Decimal

from python import profile_dataset


class ProfileDatasetUnitTests(unittest.TestCase):
    def test_short_utc_offset_parses(self) -> None:
        parsed = profile_dataset.parse_source_timestamp("2026/04/10 14:01:17+00")
        self.assertEqual(parsed.isoformat(), "2026-04-10T14:01:17+00:00")

    def test_decimal_parser_distinguishes_blank_and_number(self) -> None:
        self.assertIsNone(profile_dataset.parse_decimal(""))
        self.assertIsNone(profile_dataset.parse_decimal("not-a-number"))
        self.assertEqual(profile_dataset.parse_decimal("30.25"), Decimal("30.25"))

    def test_point_in_polygon_includes_boundary(self) -> None:
        polygon = [
            [[0.0, 0.0], [2.0, 0.0], [2.0, 2.0], [0.0, 2.0], [0.0, 0.0]]
        ]
        self.assertTrue(profile_dataset.point_in_polygon(1.0, 1.0, polygon))
        self.assertTrue(profile_dataset.point_in_polygon(2.0, 1.0, polygon))
        self.assertFalse(profile_dataset.point_in_polygon(3.0, 1.0, polygon))

    def test_point_in_polygon_excludes_hole(self) -> None:
        polygon = [
            [[0.0, 0.0], [4.0, 0.0], [4.0, 4.0], [0.0, 4.0], [0.0, 0.0]],
            [[1.0, 1.0], [3.0, 1.0], [3.0, 3.0], [1.0, 3.0], [1.0, 1.0]],
        ]
        self.assertFalse(profile_dataset.point_in_polygon(2.0, 2.0, polygon))
        self.assertTrue(profile_dataset.point_in_polygon(0.5, 0.5, polygon))

    def test_duplicate_stats_report_groups_and_extra_rows(self) -> None:
        rows = [{"uuid": "a"}, {"uuid": "a"}, {"uuid": "b"}]
        result = profile_dataset.duplicate_stats(rows, ["uuid"])
        self.assertEqual(
            result,
            {
                "duplicate_groups": 1,
                "rows_in_duplicate_groups": 2,
                "extra_rows_beyond_first": 1,
            },
        )


if __name__ == "__main__":
    unittest.main()
