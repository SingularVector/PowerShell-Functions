#Requires -Version 7.0
<#
.NOTES
===========================================================================
Created on:     2026-12-07
Last Modified:  2026-12-07
Created by:     SingularVector
Filename:       Compare-CsvByKey.ps1
===========================================================================

.SYNOPSIS
    Compare two CSV exports by a unique column.

.EXAMPLE
    ./Compare-CsvByKey.ps1 -BeforePath ./before.csv -AfterPath ./after.csv -Key EmployeeID
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [ValidateNotNullOrEmpty()]
    [string]$BeforePath,

    [Parameter(Mandatory)]
    [ValidateNotNullOrEmpty()]
    [string]$AfterPath,

    [Parameter(Mandatory)]
    [ValidateNotNullOrEmpty()]
    [string]$Key
)

$ErrorActionPreference = 'Stop'

# Match one CSV field at the current position, including its separator.
# Quoted fields can contain commas, line breaks and escaped double quotes.
$csvField = [regex]'\G(?:"(?<quoted>(?:[^"]|"")*)"|(?<plain>[^",\r\n]*))(?<separator>,|\r\n|\n|\r|\z)'

function Read-CsvRecord
{
    param([string]$Text, [ref]$Offset, [string]$Path, [int]$Record)

    $values = [System.Collections.Generic.List[string]]::new()
    do
    {
        $field = $csvField.Match($Text, $Offset.Value)
        if (!$field.Success)
        {
            throw "Malformed CSV in '$Path' at record $Record."
        }

        if ($field.Groups['quoted'].Success)
        {
            $values.Add($field.Groups['quoted'].Value.Replace('""', '"'))
        }
        else
        {
            $values.Add($field.Groups['plain'].Value)
        }

        $Offset.Value += $field.Length
    } while ($field.Groups['separator'].Value -eq ',')

    # Keep even a single field as an array.
    , $values.ToArray()
}

function Read-Export
{
    param([string]$Path, [string]$KeyColumn)

    $file = Get-Item -LiteralPath $Path
    if ($file -isnot [System.IO.FileInfo])
    {
        throw "Expected a CSV file at '$Path'."
    }

    $text = [System.IO.File]::ReadAllText($file.FullName)
    $offset = 0
    $record = 1
    $columns = Read-CsvRecord -Text $text -Offset ([ref]$offset) -Path $Path -Record $record
    $positions = [System.Collections.Generic.Dictionary[string, int]]::new([StringComparer]::OrdinalIgnoreCase)

    for ($index = 0; $index -lt $columns.Count; $index++)
    {
        $column = $columns[$index]
        if ([string]::IsNullOrWhiteSpace($column) -or !$positions.TryAdd($column, $index))
        {
            throw "Blank or duplicate column name in '$Path'."
        }
    }

    if (!$positions.ContainsKey($KeyColumn))
    {
        throw "Key column '$KeyColumn' is missing from '$Path'."
    }

    # Match IDs exactly as exported. In particular, 001 and 1 are different IDs.
    $records = [System.Collections.Generic.Dictionary[string, string[]]]::new([StringComparer]::Ordinal)
    $keys = [System.Collections.Generic.List[string]]::new()

    while ($offset -lt $text.Length)
    {
        $record++
        $start = $offset
        $values = Read-CsvRecord -Text $text -Offset ([ref]$offset) -Path $Path -Record $record

        # Ignore empty lines outside quoted fields.
        if ($values.Count -eq 1 -and $text[$start] -in @("`r", "`n"))
        {
            continue
        }
        if ($values.Count -ne $columns.Count)
        {
            throw "Unexpected number of fields in '$Path' at record $record."
        }

        $id = $values[$positions[$KeyColumn]]
        if ([string]::IsNullOrWhiteSpace($id))
        {
            throw "Blank key in '$Path' at record $record."
        }
        if (!$records.TryAdd($id, $values))
        {
            throw "Duplicate key '$id' in '$Path' at record $record."
        }

        $keys.Add($id)
    }

    [pscustomobject]@{
        Columns   = $columns
        Positions = $positions
        Records   = $records
        Keys      = $keys
    }
}

# Validate both exports before writing any results to the pipeline.
$before = Read-Export -Path $BeforePath -KeyColumn $Key
$after = Read-Export -Path $AfterPath -KeyColumn $Key

if ($before.Columns.Count -ne $after.Columns.Count)
{
    throw 'The two CSV files must have the same column names.'
}
foreach ($column in $before.Columns)
{
    if (!$after.Positions.ContainsKey($column))
    {
        throw "Column '$column' is missing from '$AfterPath'."
    }
}

foreach ($id in $before.Keys)
{
    if (!$after.Records.ContainsKey($id))
    {
        [pscustomobject]@{ Status = 'Removed'; Key = $id; Column = $null; Before = $null; After = $null }
        continue
    }

    foreach ($column in $before.Columns)
    {
        if ([string]::Equals($column, $Key, [StringComparison]::OrdinalIgnoreCase))
        {
            continue
        }

        $oldValue = $before.Records[$id][$before.Positions[$column]]
        $newValue = $after.Records[$id][$after.Positions[$column]]

        if (![string]::Equals($oldValue, $newValue, [StringComparison]::Ordinal))
        {
            [pscustomobject]@{
                Status = 'Changed'
                Key    = $id
                Column = $column
                Before = $oldValue
                After  = $newValue
            }
        }
    }
}

foreach ($id in $after.Keys)
{
    if (!$before.Records.ContainsKey($id))
    {
        [pscustomobject]@{ Status = 'Added'; Key = $id; Column = $null; Before = $null; After = $null }
    }
}
