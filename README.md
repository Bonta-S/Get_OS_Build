# Get-OS-Build

A PowerShell script that takes a list of device serial numbers and reports
back the **OS version** of each matching Intune-managed device, exported to
CSV.

## What it does

1. Reads serial numbers from a file (one per line) — chosen via a file-picker
   dialog or passed with `-SourceFile`.
2. Pulls all Intune managed devices through Microsoft Graph.
3. Matches devices by serial number and exports `DeviceName`, `SerialNumber`,
   and `OsVersion` to a timestamped CSV next to the source file.
4. Warns you about serial numbers that had **no** matching device, so nothing
   silently disappears from your reconciliation.

## Requirements

- The [Microsoft Graph PowerShell SDK](https://learn.microsoft.com/en-us/powershell/microsoftgraph/installation):
  ```powershell
  Install-Module Microsoft.Graph -Scope CurrentUser
  ```
- Graph permission to read Intune managed devices
  (`DeviceManagementManagedDevices.Read.All`) — granted interactively at
  sign-in or already consented for your account.
- Windows (uses a WinForms file picker when no `-SourceFile` is given).

## Usage

```powershell
# Interactive — file picker for the serial list
.\Get-OSBuild.ps1

# Explicit source file, quiet sign-in
.\Get-OSBuild.ps1 -SourceFile C:\Temp\serials.txt -NoWelcome
```

The source file can be a `.txt` or `.csv`; blank lines and lines starting
with `#` are ignored. Duplicate serials are de-duplicated automatically.

## Output

A UTF-8 CSV named `yyyyMMdd-HHmm_Device_OS_Versions.csv`, written to the same
folder as the source file:

| Column        | Contents                            |
|---------------|-------------------------------------|
| `DeviceName`  | Intune device name                  |
| `SerialNumber`| Device serial number                |
| `OsVersion`   | OS build reported by Intune         |

## Notes & limitations

- The script downloads **all** managed devices before filtering locally. For
  fleets of a few thousand devices this is quick and reliable; for very large
  tenants consider filtering server-side with Graph `$filter` queries instead.
- Serial-number matching is case-insensitive, but watch for lookalike
  characters (O vs 0) when serials are typed by hand.
- Devices that exist in Intune but are retired/offboarded may still appear
  depending on retention — verify against the device list if the report feeds
  a compliance process.

## License

MIT — see [LICENSE](LICENSE).
