# Port Checker - IIS Configuration PowerShell Script
# Run this script as Administrator

param(
    [Parameter(Mandatory=$true)]
    [string]$WebsiteName,
    
    [Parameter(Mandatory=$true)]
    [string]$PhysicalPath,
    
    [Parameter(Mandatory=$false)]
    [string]$Port = "80"
)

# Check if running as administrator
if (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Error "This script must be run as Administrator"
    exit 1
}

# Import IIS module
Import-Module WebAdministration

Write-Host "========================================" -ForegroundColor Green
Write-Host "Port Checker - IIS Configuration Script" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""

try {
    # Check if website already exists
    $existingSite = Get-Website -Name $WebsiteName -ErrorAction SilentlyContinue
    
    if ($existingSite) {
        Write-Host "Website '$WebsiteName' already exists. Updating..." -ForegroundColor Yellow
        Set-ItemProperty -Path "IIS:\Sites\$WebsiteName" -Name "PhysicalPath" -Value $PhysicalPath
    } else {
        Write-Host "Creating new website '$WebsiteName'..." -ForegroundColor Green
        New-Website -Name $WebsiteName -PhysicalPath $PhysicalPath -Port $Port
    }
    
    # Create application pool if it doesn't exist
    $appPoolName = "$WebsiteName-AppPool"
    $existingPool = Get-IISAppPool -Name $appPoolName -ErrorAction SilentlyContinue
    
    if (-not $existingPool) {
        Write-Host "Creating application pool '$appPoolName'..." -ForegroundColor Green
        New-WebAppPool -Name $appPoolName
    }
    
    # Configure application pool
    Write-Host "Configuring application pool settings..." -ForegroundColor Green
    Set-ItemProperty -Path "IIS:\AppPools\$appPoolName" -Name "managedRuntimeVersion" -Value ""
    Set-ItemProperty -Path "IIS:\AppPools\$appPoolName" -Name "managedPipelineMode" -Value "Integrated"
    
    # Assign application pool to website
    Set-ItemProperty -Path "IIS:\Sites\$WebsiteName" -Name "applicationPool" -Value $appPoolName
    
    # Enable FastCGI if not already enabled
    $fastCGI = Get-WindowsFeature -Name "Web-CGI" -ErrorAction SilentlyContinue
    if (-not $fastCGI.Installed) {
        Write-Host "Installing FastCGI feature..." -ForegroundColor Green
        Install-WindowsFeature -Name "Web-CGI"
    }
    
    # Set permissions
    Write-Host "Setting file permissions..." -ForegroundColor Green
    $acl = Get-Acl $PhysicalPath
    $rule = New-Object System.Security.AccessControl.FileSystemAccessRule("IIS_IUSRS", "ReadAndExecute", "ContainerInherit,ObjectInherit", "None", "Allow")
    $acl.SetAccessRule($rule)
    Set-Acl $PhysicalPath $acl
    
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "IIS Configuration Completed Successfully!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "Website: $WebsiteName" -ForegroundColor Cyan
    Write-Host "Physical Path: $PhysicalPath" -ForegroundColor Cyan
    Write-Host "Port: $Port" -ForegroundColor Cyan
    Write-Host "Application Pool: $appPoolName" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor Yellow
    Write-Host "1. Update web.config with correct paths" -ForegroundColor White
    Write-Host "2. Ensure Python and wfastcgi are installed" -ForegroundColor White
    Write-Host "3. Test the application" -ForegroundColor White
    Write-Host ""
    
} catch {
    Write-Error "An error occurred: $($_.Exception.Message)"
    exit 1
}
