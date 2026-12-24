# Connect to Microsoft Graph
Connect-MgGraph

# Prompt user to select CSV file
Add-Type -AssemblyName System.Windows.Forms
$dialog = New-Object System.Windows.Forms.OpenFileDialog
$dialog.InitialDirectory = [Environment]::GetFolderPath('Personal')
$dialog.Filter = "CSV files (*.csv)|*.csv|All files (*.*)|*.*"

if ($dialog.ShowDialog() -eq 'OK') {
    $SourceFile = $dialog.FileName
    Write-Host "You selected: $SourceFile"
} else {
    Write-Host "No file selected."
    exit
}

# Read serial numbers from CSV and trim whitespace
$serialNumbers = Get-Content -Path $SourceFile | ForEach-Object { $_.Trim() }

# Get all managed devices
$managedDevices = Get-MgDeviceManagementManagedDevice -All

# Filter devices by serial number and select desired properties
$filteredDevices = $managedDevices |
    Where-Object { $serialNumbers -contains $_.SerialNumber } |
    Select-Object DeviceName, SerialNumber, OsVersion

# Prepare export path and file name
$outputPath = (Get-Item $SourceFile).DirectoryName
$outputFileName = "$(Get-Date -Format 'yyyyMMdd-HHmm')_Device_OS_Versions.csv"
$outputFullPath = Join-Path $outputPath $outputFileName

# Export filtered results to CSV
$filteredDevices | Export-Csv -Path $outputFullPath -NoTypeInformation

Write-Host "`nDone! Results saved to: $outputFullPath"