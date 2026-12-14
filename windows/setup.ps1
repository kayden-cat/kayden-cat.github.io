# 포트폴리오 작업 준비 스크립트 (windows\setup.cmd 를 더블클릭하면 실행돼요).
# 하는 일: 필요한 프로그램 설치 → Git 설정 → GitHub 로그인 → 사이트 점검.
# 여러 번 실행해도 안전해요. 이미 된 단계는 건너뛰어요.

# 오류가 나도 바로 멈추지 않고, 각 단계에서 직접 결과를 확인해요.
# (Windows PowerShell 5.1은 프로그램이 경고만 내도 멈추는 문제가 있어서 'Continue'를 써요.)
$ErrorActionPreference = 'Continue'
# 점검 결과의 기호(✅ 등)와 한글이 깨지지 않게 출력 인코딩을 UTF-8로 맞춰요.
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

# 이 파일은 windows\ 안에 있어요. 그 위 폴더가 프로젝트 폴더예요.
$root = Split-Path -Parent $PSScriptRoot
Set-Location -LiteralPath $root

function Step($msg) { Write-Host ''; Write-Host "== $msg ==" -ForegroundColor Cyan }
function Ok($msg) { Write-Host "  [OK] $msg" -ForegroundColor Green }
function Warn($msg) { Write-Host "  [주의] $msg" -ForegroundColor Yellow }
function Fail($msg) {
  Write-Host "  [실패] $msg" -ForegroundColor Red
  Write-Host '  이 창의 글자를 복사하거나 사진으로 찍어 두고, 도움을 받을 때 보여주세요.' -ForegroundColor Red
  exit 1
}
# 프로그램을 새로 설치하면 PATH(프로그램 위치 목록)가 바뀌어요. 창을 다시 열지 않아도 되게 새로 읽어요.
function Refresh-Path {
  $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
}
function Has($cmd) { [bool](Get-Command $cmd -ErrorAction SilentlyContinue) }

Write-Host '포트폴리오 작업 준비를 시작해요. 5~15분 걸려요. 창을 닫지 마세요.' -ForegroundColor Cyan

Step '1. 폴더 위치 확인'
if (-not (Test-Path -LiteralPath (Join-Path $root '.git'))) {
  Fail '.git 폴더가 없어요. 압축 파일을 처음부터 다시 풀어 주세요 (가이드 2장).'
}
if ($root -match 'OneDrive') {
  Warn "지금 위치: $root"
  Warn 'OneDrive 폴더 안에 있으면 파일이 꼬일 수 있어요. C:\kayden-portfolio 로 옮기는 걸 추천해요.'
}
# 인터넷에서 받은 파일에 붙는 '차단' 표시를 지워서 경고창이 반복되지 않게 해요.
Get-ChildItem -LiteralPath $root -Recurse -File -ErrorAction SilentlyContinue | Unblock-File -ErrorAction SilentlyContinue
Ok $root

Step '2. 프로그램 설치 (Git, Hugo, FFmpeg, GitHub CLI)'
if (-not (Has 'winget')) {
  Fail 'winget(앱 설치 관리자)이 없어요. Microsoft Store에서 "앱 설치 관리자(App Installer)"를 업데이트한 뒤 다시 실행하세요.'
}
# Id = winget 패키지 이름, Cmd = 설치 후 생기는 명령어 이름
$tools = @(
  @{ Name = 'Git (Git Bash 포함)'; Id = 'Git.Git'; Cmd = 'git' },
  @{ Name = 'Hugo (사이트 만드는 프로그램)'; Id = 'Hugo.Hugo.Extended'; Cmd = 'hugo' },
  @{ Name = 'FFmpeg (사진/영상 줄이는 프로그램)'; Id = 'Gyan.FFmpeg'; Cmd = 'ffmpeg' },
  @{ Name = 'GitHub CLI (GitHub 로그인 도구)'; Id = 'GitHub.cli'; Cmd = 'gh' }
)
# Hugo는 GitHub의 자동 빌드와 같은 버전을 써야 결과가 똑같아요. 버전은 .github\workflows\hugo.yml 에서 읽어요.
$hugoVersion = (Select-String -LiteralPath (Join-Path $root '.github\workflows\hugo.yml') -Pattern 'HUGO_VERSION:\s*([0-9.]+)').Matches[0].Groups[1].Value
foreach ($t in $tools) {
  Refresh-Path
  if (Has $t.Cmd) { Ok "$($t.Name) - 이미 있어요"; continue }
  Write-Host "  $($t.Name) 설치 중... '이 앱이 디바이스를 변경하도록 허용' 창이 뜨면 [예]를 눌러요."
  $versionArgs = @()
  if ($t.Cmd -eq 'hugo' -and $hugoVersion) { $versionArgs = @('--version', $hugoVersion) }
  winget install --id $t.Id --exact --source winget @versionArgs --accept-package-agreements --accept-source-agreements
  Refresh-Path
  # 그 버전이 winget에 없으면 최신 버전으로 다시 시도해요 (버전 차이는 아래에서 알려줘요).
  if (-not (Has $t.Cmd) -and $versionArgs.Count -gt 0) {
    winget install --id $t.Id --exact --source winget --accept-package-agreements --accept-source-agreements
    Refresh-Path
  }
  # 설치 결과 코드보다 '명령어가 실제로 생겼는지'로 판단해요 (이미 설치됨 같은 코드도 있어서).
  if (Has $t.Cmd) { Ok "$($t.Name) - 설치 완료" } else { Fail "$($t.Name) 설치가 안 됐어요. 컴퓨터를 다시 시작한 뒤 setup.cmd 를 한 번 더 실행해 보세요." }
}
# Hugo가 이미 있었는데 버전이 다르면 알려만 줘요 (대부분 괜찮지만, GitHub 빌드만 실패하면 이게 원인일 수 있어요).
$localHugo = (hugo version) -replace '^hugo v([0-9.]+).*$', '$1'
if ($hugoVersion -and $localHugo -ne $hugoVersion) { Warn "이 컴퓨터 Hugo $localHugo / GitHub 빌드 Hugo $hugoVersion (버전 다름)" }
if (-not (Has 'ffprobe')) { Fail 'ffprobe 가 없어요 (FFmpeg 일부). 컴퓨터를 다시 시작한 뒤 다시 실행해 보세요.' }
$gitBash = Join-Path $env:ProgramFiles 'Git\bin\bash.exe'
if (-not (Test-Path -LiteralPath $gitBash)) { $gitBash = Join-Path $env:LOCALAPPDATA 'Programs\Git\bin\bash.exe' }
if (-not (Test-Path -LiteralPath $gitBash)) { Fail 'Git Bash(bash.exe)를 찾지 못했어요. Git을 다시 설치해 주세요.' }
Ok "Git Bash: $gitBash"

Step '3. Git 설정 (이 폴더에만 적용)'
# 압축 파일이 다른 사용자 이름으로 만들어졌으면 Git이 '안전하지 않은 폴더'라고 거부할 수 있어요.
$probe = git -C $root status 2>&1 | Out-String
if ($probe -match 'dubious ownership') {
  git config --global --add safe.directory ($root -replace '\\', '/')
  Ok '이 폴더를 안전한 폴더로 등록했어요'
}
# Windows는 '실행 가능' 표시가 없어서, 그 차이를 변경으로 착각하지 않게 해요.
git -C $root config --local core.filemode false
$name = git -C $root config --local --get user.name
$email = git -C $root config --local --get user.email
if (-not $name -or -not $email) { Fail '이 폴더의 Git 이름/이메일 설정이 없어요. 압축 파일을 처음부터 다시 풀어 주세요.' }
Ok "커밋에 적히는 이름: $name <$email>"
# 저장소 주소에서 GitHub 계정 이름을 읽어요 (예: https://github.com/kayden-cat/kayden-cat.github.io.git).
$remote = git -C $root remote get-url origin
if ($remote -match 'github\.com[:/]([^/]+)/([^/]+?)(\.git)?$') {
  $owner = $Matches[1]; $repoName = $Matches[2]
} else { Fail "저장소 주소를 읽지 못했어요: $remote" }
$httpsUrl = "https://github.com/$owner/$repoName.git"
if ($remote -ne $httpsUrl) { git -C $root remote set-url origin $httpsUrl; Ok "저장소 주소를 $httpsUrl 로 바꿨어요" } else { Ok "저장소: $httpsUrl" }

Step "4. GitHub 로그인 ($owner 계정)"
gh auth status --hostname github.com *> $null
if ($LASTEXITCODE -ne 0) {
  Write-Host '  잠시 후 8자리 코드(예: ABCD-1234)가 나와요. 엔터를 누르면 브라우저가 열려요.'
  Write-Host "  브라우저에서 $owner 계정으로 로그인하고, 그 코드를 입력한 뒤 [Authorize]를 눌러요."
  gh auth login --hostname github.com --git-protocol https --web
  if ($LASTEXITCODE -ne 0) { Fail 'GitHub 로그인이 끝나지 않았어요. setup.cmd 를 다시 실행해 주세요.' }
}
$login = gh api user --jq .login
if (-not $login) { Fail 'GitHub 계정 정보를 읽지 못했어요. 인터넷 연결을 확인하고 setup.cmd 를 다시 실행해 주세요.' }
if ($login -ne $owner) {
  Fail "지금 로그인된 GitHub 계정은 '$login' 이에요. '$owner' 계정이어야 해요. 명령: gh auth logout 후 setup.cmd 다시 실행."
}
# git push 할 때 gh 로그인을 쓰도록 연결해요 (비밀번호를 따로 입력할 필요가 없어져요).
gh auth setup-git --hostname github.com
Ok "GitHub 로그인: $login"

Step '5. GitHub 연결 확인 + 최신 내용 받기'
git -C $root fetch origin
if ($LASTEXITCODE -ne 0) { Fail 'GitHub에서 내용을 받아오지 못했어요. 인터넷 연결과 로그인을 확인해 주세요.' }
git -C $root pull --ff-only
if ($LASTEXITCODE -ne 0) { Warn '최신 내용을 자동으로 합치지 못했어요 (git pull 실패). 이 메시지를 보여주고 도움을 받으세요.' } else { Ok '최신 상태예요' }

Step '6. 사이트 점검 (처음엔 사진 크기 변환 때문에 몇 분 걸려요)'
& $gitBash windows/run.sh check
if ($LASTEXITCODE -ne 0) { Fail '점검에서 문제가 나왔어요. 위의 빨간 줄을 확인해 주세요.' }

Step '7. 바탕화면 바로가기'
# 프로젝트 폴더를 쉽게 찾도록 바탕화면에 바로가기를 만들어요.
$desktop = [Environment]::GetFolderPath('Desktop')
$shortcut = (New-Object -ComObject WScript.Shell).CreateShortcut((Join-Path $desktop '내 포트폴리오 폴더.lnk'))
$shortcut.TargetPath = $root
$shortcut.Save()
Ok '바탕화면에 "내 포트폴리오 폴더" 바로가기를 만들었어요'

Write-Host ''
Write-Host '모든 준비가 끝났어요!' -ForegroundColor Green
Write-Host '다음: 설명서의 다음 장으로 넘어가세요.' -ForegroundColor Green
