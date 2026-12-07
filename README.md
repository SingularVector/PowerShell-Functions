# PowerShell-Functions

Standalone PowerShell functions and task-specific scripts for systems administration and automation. Each utility can document its own requirements, usage and examples.

## Find your way around

| What you need | Where to look |
| --- | --- |
| A reusable PowerShell function | [Standalone functions](#standalone-functions) and [modernized functions](#modernized-functions) |
| A script or sample from a SingularVector article | [Article companion scripts](#article-companion-scripts) |
| Compatibility, behaviour and migration notes | [docs/](./docs/) |
| Test suites and setup helpers | [Tests/](./Tests/) and [scripts/](./scripts/) |

## Article companion scripts

New task-specific scripts and runnable article samples go in `utilities/<CommandName>/`. Each utility gets a short README with a runnable example and its PowerShell requirements. Keep any small sample inputs alongside the script. Use synthetic data in the samples.

Link from the article to the utility's GitHub folder. When an article needs to reproduce a specific version, link to the folder at that commit. Existing function paths are public entry points and stay where readers and current callers expect them.

- [Compare-CsvByKey](./utilities/Compare-CsvByKey/) — identify added and removed records and see which fields changed between two CSV exports.

## Try one standalone function

From the repository root, in PowerShell 7.1 or later:

```powershell
# Load the logging implementation and collect one entry in memory.
. ./New-LogEntry/New-LogEntry.ps1

New-LogEntry -LogMessage 'Daily report started' -BufferOnly
New-LogEntry -GetBuffer
New-LogEntry -ClearBuffer
```

The buffer returns one timestamped `INFO` entry; the final command clears it.
This example does not create a log file or import the IT-ToolBox module.

| Scope | Requirements | Verification |
| --- | --- | --- |
| Standalone functions; compatibility varies by function | The logger example supports PowerShell 7.1+ on Windows, Linux and macOS; other implementations have their own requirements | See each function's tests and compatibility notes; there is no single release version for the whole collection |

## Modernized functions

### New-LogEntry

A PowerShell 7+ logging implementation for production automation with:

- INFO, WARNING, and ERROR severity levels
- file and console output
- pipeline input and multiline-message handling
- in-memory buffering with retrieve, flush, and clear operations
- named mutex protection for concurrent file writers
- configurable lock timeout and abandoned-mutex handling
- opt-in secret redaction
- explicit pass-through output
- private helper functions and Pester 5 tests

See [`New-LogEntry/`](./New-LogEntry/) for documentation, source, tests, and change history.

### New-ApiRequest

The standalone OAuth-style request helper now follows the IT-ToolBox implementation. It requires PowerShell 7.4+, defaults to a form POST, supports dictionary headers and prevents client secrets from entering GET URLs. See [usage and migration notes](./docs/New-ApiRequest.md) and [tests](./Tests/New-ApiRequest.Tests.ps1). No module installation is required.

### String conversion, email/DN validation and elapsed time

`New-StringConversion`, `Test-IsEmail`, `Test-IsValidDn` and `Get-ElapsedTime` now use the IT-ToolBox implementations with a PowerShell 7.4 baseline. Dot-source the existing root files as before, keeping `Private/` alongside them. No IT-ToolBox installation is required. See [alignment and migration notes](./docs/ToolboxAlignment.md) and [tests](./Tests/ToolboxAlignment.Tests.ps1).

### UPN generation and directory lookup

`Get-UniqueUPN` and `Test-UPNExist` now use explicit forest/domain lookup scope, escaped LDAP equality filters, bounded collision checks and independent name formatting. Generated names now follow the same ASCII username and DNS/IDN suffix policy as `Test-IsValidUpn`; unsupported names require explicit normalization. `Test-IsValidUpn` is also available standalone. They require PowerShell 7.4; actual lookups additionally require the ActiveDirectory module and directory connectivity. See [usage and compatibility notes](./docs/UPN.md). These are availability checks, not atomic reservations.

### Convert-EmlFile

Cross-platform MIME parsing now replaces the Windows-only COM result with detached message objects. Requires PowerShell 7.4 and explicit installation of pinned MimeKitLite: `./scripts/Install-EmlDependency.ps1`. Parsing itself never downloads dependencies. See [output schema and migration notes](./docs/Convert-EmlFile.md), especially changes from CDO.Message.

## Standalone functions

The repository also contains standalone utilities including:

- [`New-Timer`](./New-Timer.ps1) — creates and starts a `System.Diagnostics.Stopwatch` timer
- [`Get-ElapsedTime`](./Get-ElapsedTime.ps1) — returns elapsed-time information for a stopwatch
- [`Stop-Timer`](./Stop-Timer.ps1) — stops an existing stopwatch
- [`Get-TimerStatus`](./Get-TimerStatus.ps1) — returns the running state of a stopwatch
- [`New-ApiRequest`](./New-ApiRequest.ps1) — helper for API calls using OAuth2 authentication
- [`Test-IsGuid`](./Test-IsGuid.ps1) — validates GUID strings
- [`Convert-EmlFile`](./Convert-EmlFile.ps1) — parses local MIME messages into detached PowerShell objects
- [`New-StringConversion`](./New-StringConversion.ps1) — handles selected string/character conversion scenarios
- [`Test-IsRegistryKey`](./Test-IsRegistryKey.ps1) — validates registry keys for use by `Export-Registry`
- [`Export-Registry`](./Export-Registry.ps1) — exports registry data to CSV or XML
- [`Test-IsValidDn`](./Test-IsValidDn.ps1) — validates Active Directory distinguished-name input
- [`Get-UniqueUPN`](./Get-UniqueUPN.ps1) — generates or resolves unique UPN values
- [`Test-UpnExist`](./Test-UpnExist.ps1) — checks UPN existence

Some standalone functions predate the current PowerShell 7 modernization effort and may reflect the platform assumptions and coding practices of their original release. They are retained as part of the repository's history until each function is reviewed individually.

## Direction

Current maintenance focuses on:

- PowerShell 7+ for newly modernized code
- explicit public/private boundaries where a function requires supporting helpers
- Pester tests for behavior that is actively maintained
- clearer compatibility and platform documentation
- preserving useful history without rewriting working code purely for stylistic reasons

Functions may later be incorporated into dedicated modules when that provides a clearer public API.

## License

Unless a function states otherwise, repository content is released under the [MIT License](./LICENSE).
