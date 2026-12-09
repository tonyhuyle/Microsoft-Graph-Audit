# THL IAM Audit - Group Summary

$ErrorActionPreference = "Stop"

#Locate project directory
$projectRoot = Split-Path -Parent $PSScriptRoot
$outputPath = Join-Path $projectRoot "inventory/group-summary.csv"

# Retrieve all groups and their membership properties
$groups = @(Get-MgGroup -All -Property Id,DisplayName,GroupTypes,SecurityEnabled,MailEnabled)

# Build one summary record per group
$summary = foreach ($group in $groups) {

    # Retrieve direct user memberships
    $members = @(Get-MgGroupMemberAsUser -GroupId $group.Id -All)

    # Determine group type
    if ($group.GroupTypes -contains "Unified") {
        $groupType = "Microsoft 365"
    }
    elseif ($group.SecurityEnabled) {
        $groupType = "Security"
    }
    else {
        $groupType = "Other"
    }

    # Determine membership type
    if ($group.GroupTypes -contains "DynamicMembership") {
        $membershipType = "Dynamic"
    }
    else {
        $membershipType = "Assigned"
    }

    [PSCustomObject]@{
        GroupName       = $group.DisplayName
        GroupType       = $groupType
        MembershipType  = $membershipType
        MemberCount     = $members.Count
        SecurityEnabled = $group.SecurityEnabled
    }
}

# Create output directory if needed
New-Item -ItemType Directory -Path (Split-Path $outputPath) -Force | Out-Null

# Export the summary to CSV
$summary |
    Sort-Object GroupName |
    Export-Csv -Path $outputPath -NoTypeInformation -Encoding utf8

# Display summary
$summary |
    Sort-Object GroupName |
    Format-Table -AutoSize

Write-Host "Groups exported: $($summary.Count)"
Write-Host "CSV saved to: $outputPath"