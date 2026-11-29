# PowerShell script to install Git, GitHub CLI, and push this chat repository to GitHub Pages
Write-Host "=== Setting up Git & GitHub CLI ===" -ForegroundColor Cyan

# 1. Install Git if missing
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Host "Installing Git..." -ForegroundColor Yellow
    winget install --id Git.Git -e --source winget --accept-source-agreements --accept-package-agreements
    $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
}

# 2. Install GitHub CLI if missing
if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
    Write-Host "Installing GitHub CLI (gh)..." -ForegroundColor Yellow
    winget install --id GitHub.cli -e --source winget --accept-source-agreements --accept-package-agreements
    $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
}

# 3. Check login
Write-Host "`n=== Checking GitHub Authentication ===" -ForegroundColor Cyan
gh auth status
if ($LASTEXITCODE -ne 0) {
    Write-Host "`nPlease sign in to GitHub:" -ForegroundColor Yellow
    gh auth login --web -h github.com
}

# 4. Initialize Git Repo & Push
Write-Host "`n=== Initializing & Pushing Repository ===" -ForegroundColor Cyan
Set-Location -LiteralPath $PSScriptRoot

if (-not (Test-Path .git)) {
    git init -b main
    git add -A
    git commit -m "Initial WhatsApp Web Chat Archive"
}

$repoName = Read-Host "Enter new GitHub repository name [default: mortal-company-chat]"
if ([string]::IsNullOrWhiteSpace($repoName)) {
    $repoName = "mortal-company-chat"
}

$visibility = Read-Host "Repository visibility (public / private) [default: public]"
if ([string]::IsNullOrWhiteSpace($visibility)) {
    $visibility = "public"
}

gh repo create $repoName --$visibility --source=. --remote=origin --push

# 5. Enable GitHub Pages
Write-Host "`nEnabling GitHub Pages on main branch..." -ForegroundColor Cyan
gh api -X POST "repos/{owner}/$repoName/pages" -f "source[branch]=main" -f "source[path]=/" 2>$null

$username = (gh api user --jq .login)
$pagesUrl = "https://$username.github.io/$repoName/"

Write-Host "`n========================================================" -ForegroundColor Green
Write-Host "SUCCESS! Your repository has been created and pushed." -ForegroundColor Green
Write-Host "GitHub Pages URL: $pagesUrl" -ForegroundColor Cyan
Write-Host "========================================================" -ForegroundColor Green
