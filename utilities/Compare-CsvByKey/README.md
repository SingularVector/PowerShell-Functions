# Compare-CsvByKey

Compare two CSV exports by a column that uniquely identifies each record. Requires PowerShell 7 or later. The script reads both files and returns objects without modifying either input.

## Try the sample

From this directory:

```powershell
./Compare-CsvByKey.ps1 -BeforePath ./before.csv -AfterPath ./after.csv -Key EmployeeID
```

| Status | Key | Column | Before | After |
| --- | --- | --- | --- | --- |
| Changed | 1005 | Department | Operations | Engineering |
| Removed | 1009 | | | |
| Added | 1012 | | | |

Each changed field gets its own row. Added and removed records get one row containing their key. Unchanged records produce no output.

To save the same results as CSV:

```powershell
./Compare-CsvByKey.ps1 -BeforePath ./before.csv -AfterPath ./after.csv -Key EmployeeID |
    Export-Csv ./changes.csv -NoTypeInformation
```

Use comma-separated exports with matching column names. Row and column order can differ. Column names are case-insensitive, while IDs and field values are compared exactly, with case, spaces and leading zeros preserved. A file with just the header represents an empty export. Blank or duplicate keys and mismatched columns cause the comparison to stop before returning any results.
