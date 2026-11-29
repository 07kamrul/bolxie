# Store listings

One folder per locale (Play Console / App Store Connect names).
Limits: `title.txt` <= 30 chars, `short_description.txt` <= 80,
`full_description.txt` <= 4000, `ios_keywords.txt` <= 100.
Validate with `python tool/check_listings.py`.
Keep keywords natural; stuffing is penalised by both stores.
