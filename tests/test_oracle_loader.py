import unittest

from python import load_oracle


class OracleLoaderContractTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.rows = load_oracle.read_prepared_rows(load_oracle.DEFAULT_INPUT)

    def test_exact_project_record_count(self) -> None:
        self.assertEqual(len(self.rows), 600)

    def test_identifiers_are_unique(self) -> None:
        uuids = [row["source_uuid"] for row in self.rows]
        osm_keys = [
            (row["osm_type_text"], row["osm_id_text"]) for row in self.rows
        ]
        self.assertEqual(len(set(uuids)), 600)
        self.assertEqual(len(set(osm_keys)), 600)

    def test_location_contract_matches_profile(self) -> None:
        assigned = sum(
            row["location_method"] == "COORDINATE_SPATIAL_JOIN"
            and bool(row["district_name"])
            for row in self.rows
        )
        unassigned = sum(not row["district_name"] for row in self.rows)
        self.assertEqual(assigned, 554)
        self.assertEqual(unassigned, 46)

    def test_insert_uses_every_bind_field(self) -> None:
        for bind_name in load_oracle.SOURCE_TO_BIND.values():
            self.assertIn(f":{bind_name}", load_oracle.INSERT_SQL)


if __name__ == "__main__":
    unittest.main()
