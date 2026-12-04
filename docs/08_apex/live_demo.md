# Phase 8 live demonstration

Keep the demonstration to about five minutes and explain the database effect
after each click.

1. **Overview:** show that the cards come from Oracle: 600 listings, 554 with
   coordinates, 27 missing names and 73 baseline open reviews.
2. **Directory:** filter for Pharmacy and City of Kigali, then open one result.
3. **Details:** explain the real source UUID and the difference between a
   missing value and the display text `Name missing`.
4. **Secure action:** as the editor, flag the listing with a reason and note.
   Explain that APEX called the PL/SQL secure facade; it did not update a table.
5. **Visible result:** refresh Overview or Review Queue and show the open count
   increased. In SQL Developer/SQLcl, show the new review and allowed audit row.
6. **Close:** resolve or dismiss the review with a note and show the count
   returns. If safe, show one denied action and its autonomous audit record.
7. **Optional map:** show the 554 coordinate-ready listings only if map tiles
   are reliable. The directory is the fallback.

Suggested explanation: “APEX is only the screen. Oracle stores the real data,
the package checks the rules, and the audit table proves what was allowed or
denied.”
