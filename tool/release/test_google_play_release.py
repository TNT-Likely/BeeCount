import unittest
from unittest.mock import Mock, patch

from google_play_release import PACKAGE_NAME, published_floor, upload_bundle


class GooglePlayReleaseTests(unittest.TestCase):
    def setUp(self):
        self.service = Mock()
        self.edits = self.service.edits.return_value
        self.edits.insert.return_value.execute.return_value = {"id": "edit"}
        self.target = {"packageName": PACKAGE_NAME, "editId": "edit"}

    def test_reads_bundle_apk_and_track_codes_in_a_discarded_edit(self):
        self.edits.bundles.return_value.list.return_value.execute.return_value = {
            "bundles": [{"versionCode": 302}],
        }
        self.edits.apks.return_value.list.return_value.execute.return_value = {
            "apks": [{"versionCode": 307}],
        }
        self.edits.tracks.return_value.list.return_value.execute.return_value = {
            "tracks": [
                {"releases": [{"versionCodes": ["306"]}]},
                {"releases": [{"versionCodes": ["310"]}]},
            ],
        }
        self.assertEqual(published_floor(self.service), 310)
        self.edits.delete.assert_called_once_with(**self.target)
        self.edits.commit.assert_not_called()

    def test_failed_read_does_not_hide_an_api_error_or_keep_the_edit(self):
        self.edits.bundles.return_value.list.return_value.execute.side_effect = OSError("unavailable")
        with self.assertRaises(OSError):
            published_floor(self.service)
        self.edits.delete.assert_called_once_with(**self.target)
        self.edits.commit.assert_not_called()

    def test_accepted_upload_advances_floor_even_when_track_assignment_fails(self):
        self.edits.bundles.return_value.upload.return_value.execute.return_value = {"versionCode": 306}
        self.edits.tracks.return_value.update.return_value.execute.side_effect = OSError("unavailable")
        with patch("google_play_release.record_delivery") as record:
            with self.assertRaises(OSError):
                upload_bundle(self.service, object(), 306)
            record.assert_called_once_with("android", 306)
        self.edits.commit.assert_not_called()

    def test_matching_bundle_is_assigned_to_production_and_committed(self):
        self.edits.bundles.return_value.upload.return_value.execute.return_value = {"versionCode": 306}
        with patch("google_play_release.record_delivery") as record:
            upload_bundle(self.service, object(), 306)
            record.assert_called_once_with("android", 306)
        self.edits.tracks.return_value.update.assert_called_once_with(
            **self.target, track="production",
            body={"releases": [{"versionCodes": ["306"], "status": "completed"}]},
        )
        self.edits.commit.assert_called_once_with(**self.target)

    def test_rejected_upload_neither_records_floor_nor_changes_track(self):
        self.edits.bundles.return_value.upload.return_value.execute.side_effect = OSError("rejected")
        with patch("google_play_release.record_delivery") as record:
            with self.assertRaises(OSError):
                upload_bundle(self.service, object(), 306)
            record.assert_not_called()
        self.edits.tracks.assert_not_called()
        self.edits.commit.assert_not_called()


if __name__ == "__main__":
    unittest.main()
