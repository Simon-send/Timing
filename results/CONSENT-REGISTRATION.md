# Registration choices

Email registration and new Google accounts require one unchecked box covering
the privacy notice and cloud activity processing, including GPS and heart rate.
The client sends both flags to the shared registration endpoint with version
2026-12-20. Marketing email remains optional and starts unchecked. Ordinary login has no boxes.
Existing Google accounts without an unfinished-registration marker log in as
before. Users can turn cloud processing off or on in privacy settings. Withdrawal
requires confirmation because it erases cloud activities/groups across the two
apps. Marketing withdrawal does not erase activities.

Coordinate both clients with the paired Rundeanalyse backend release. Older clients
must refresh before finishing registration. Settings still use the 2026-11-16 text. Canonical
wording/version is in Rundeanalyse's saved-functions/consent-texts.json; do not
change displayed purpose wording without updating both clients and the backend.
Receipts are own-UID, revision checked and private. Interrupted registration keeps
an own-UID browser/server marker; a lost response is recovered by loading the
completed receipt before showing fresh editable choices. No mailing sender/export
or production deployment is included.

UI tests cover email signup, new and existing Google accounts, pending recovery,
unchecked defaults, revision and account changes, and a 320px profile view.
