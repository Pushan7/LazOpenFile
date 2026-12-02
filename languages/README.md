# Translating LazOpenFile

All UI captions and messages are in src/lofstrings.pas as resourcestrings.
The default interface is English. User-defined group names are stored as entered.

Copy lofstrings.pot to lofstrings.<language>.po and translate each msgstr.
Preserve %d and %s format placeholders. Do not translate internal identifiers.

Install the PO file into:

~~~text
<primary Lazarus config directory>/lazopenfile/languages/
~~~

For example, use lofstrings.uk.po for Ukrainian or lofstrings.de.po for German.
At package registration, the system locale selects the country-specific catalog
first, with the base language as fallback. Restart Lazarus after installing a PO
file. The selected OS locale can differ from an explicitly chosen IDE language.

Update the POT when adding resource strings. Lazarus updatepofiles can process
the generated lofstrings.rsj resource table.
