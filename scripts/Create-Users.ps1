
# Create-Users.ps1
# Purpose: Provision Active Directory users from a CSV file.

$ErrorActionPreference = "Stop"

# Load the Active Directory module.
Import-Module ActiveDirectory

# Define the CSV file location.
$CsvPath = "C:\Scripts\employees.csv"

# Define the domain.
$Domain = "homelab.local"

# Map each department to its OU and security group.
$DepartmentMap = @{
    "IT" = @{
        OU    = "OU=IT,OU=Users,OU=Company,DC=homelab,DC=local"
        Group = "IT-Staff"
    }
    "HR" = @{
        OU    = "OU=HR,OU=Users,OU=Company,DC=homelab,DC=local"
        Group = "HR-Staff"
    }
    "Sales" = @{
        OU    = "OU=Sales,OU=Users,OU=Company,DC=homelab,DC=local"
        Group = "Sales-Staff"
    }
}

# Generate a random temporary password.
function New-TemporaryPassword {
    $Upper   = "ABCDEFGHJKLMNPQRSTUVWXYZ"
    $Lower   = "abcdefghijkmnopqrstuvwxyz"
    $Numbers = "23456789"
    $Special = "!@#$%&*-_+"

    $AllCharacters = $Upper + $Lower + $Numbers + $Special
    $Random = [System.Security.Cryptography.RandomNumberGenerator]::Create()

    try {
        $PasswordCharacters = @(
            $Upper[[System.Security.Cryptography.RandomNumberGenerator]::Create().GetHashCode() % $Upper.Length]
        )

        # Select at least one character from each required category.
        $PasswordCharacters = @(
            $Upper[(Get-SecureIndex $Random $Upper.Length)]
            $Lower[(Get-SecureIndex $Random $Lower.Length)]
            $Numbers[(Get-SecureIndex $Random $Numbers.Length)]
            $Special[(Get-SecureIndex $Random $Special.Length)]
        )

        # Fill the rest of the password to 16 characters.
        for ($i = 0; $i -lt 12; $i++) {
            $PasswordCharacters += $AllCharacters[(Get-SecureIndex $Random $AllCharacters.Length)]
        }

        # Shuffle the characters.
        for ($i = $PasswordCharacters.Count - 1; $i -gt 0; $i--) {
            $j = Get-SecureIndex $Random ($i + 1)
            $Temp = $PasswordCharacters[$i]
            $PasswordCharacters[$i] = $PasswordCharacters[$j]
            $PasswordCharacters[$j] = $Temp
        }

        return (-join $PasswordCharacters)
    }
    finally {
        $Random.Dispose()
    }
}

# Return a cryptographically generated random index.
function Get-SecureIndex {
    param(
        [System.Security.Cryptography.RandomNumberGenerator]$Generator,
        [int]$Maximum
    )

    $Bytes = New-Object byte[] 4
    $Generator.GetBytes($Bytes)
    return ([BitConverter]::ToUInt32($Bytes, 0) % $Maximum)
}

# Confirm the CSV exists.
if (-not (Test-Path $CsvPath)) {
    throw "CSV file not found: $CsvPath"
}

# Import employee records.
$Employees = Import-Csv -Path $CsvPath

if (-not $Employees) {
    throw "The CSV file contains no employee records."
}

# Confirm the required CSV columns exist.
$RequiredColumns = @("FirstName", "LastName", "Username", "Department")
foreach ($Column in $RequiredColumns) {
    if ($Employees[0].PSObject.Properties.Name -notcontains $Column) {
        throw "Missing required CSV column: $Column"
    }
}

# Confirm the domain is available.
Get-ADDomain -Identity $Domain | Out-Null

Write-Host "`nStarting user provisioning..." -ForegroundColor Cyan

foreach ($Employee in $Employees) {
    $FirstName = $Employee.FirstName.Trim()
    $LastName  = $Employee.LastName.Trim()
    $Username  = $Employee.Username.Trim().ToLower()
    $Department = $Employee.Department.Trim().ToUpper()

    try {
        # Validate the employee information.
        if ([string]::IsNullOrWhiteSpace($FirstName) -or
            [string]::IsNullOrWhiteSpace($LastName) -or
            $Username -notmatch '^[a-z0-9._-]+$') {
            throw "Employee information is missing or invalid."
        }

        if (-not $DepartmentMap.ContainsKey($Department)) {
            throw "Unknown department: $Department"
        }

        # Check whether the username already exists.
        $ExistingUser = Get-ADUser -Filter "SamAccountName -eq '$Username'"

        if ($ExistingUser) {
            Write-Host "SKIPPED: $Username already exists." -ForegroundColor Yellow
            continue
        }

        $TargetOU = $DepartmentMap[$Department].OU
        $TargetGroup = $DepartmentMap[$Department].Group

        # Confirm the destination OU and group exist.
        Get-ADOrganizationalUnit -Identity $TargetOU | Out-Null
        Get-ADGroup -Identity $TargetGroup | Out-Null

        # Generate a temporary password.
        $TemporaryPassword = New-TemporaryPassword
        $SecurePassword = ConvertTo-SecureString $TemporaryPassword -AsPlainText -Force

        # Create the Active Directory account.
        New-ADUser `
            -Name "$FirstName $LastName" `
            -GivenName $FirstName `
            -Surname $LastName `
            -SamAccountName $Username `
            -UserPrincipalName "$Username@$Domain" `
            -Path $TargetOU `
            -AccountPassword $SecurePassword `
            -Enabled $true `
            -ChangePasswordAtLogon $true

        # Add the new account to its department security group.
        Add-ADGroupMember -Identity $TargetGroup -Members $Username

        Write-Host "CREATED: $FirstName $LastName ($Username)" -ForegroundColor Green
        Write-Host "  Department: $Department"
        Write-Host "  Security group: $TargetGroup"
        Write-Host "  Temporary password: $TemporaryPassword" -ForegroundColor Cyan

        # Clear password variables from this script's variables.
        $TemporaryPassword = $null
        $SecurePassword = $null
    }
    catch {
        Write-Host "FAILED: $Username - $($_.Exception.Message)" -ForegroundColor Red
    }
}

Write-Host "`nProvisioning process complete." -ForegroundColor Cyan
