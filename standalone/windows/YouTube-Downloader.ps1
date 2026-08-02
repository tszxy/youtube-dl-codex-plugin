Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$ErrorActionPreference = "Stop"
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$toolsDir = Join-Path $scriptDir "tools"
$script:activeProcess = $null

function Find-Executable([string]$name, [string]$portablePath) {
    if (Test-Path $portablePath) { return $portablePath }
    $command = Get-Command $name -ErrorAction SilentlyContinue
    if ($command) { return $command.Source }
    return $null
}

function Quote-Argument([string]$value) {
    if ($value -notmatch '[\s"]') { return $value }
    return '"' + ($value -replace '(\\*)"', '$1$1\"' -replace '(\\+)$', '$1$1') + '"'
}

function Add-Log([string]$message) {
    if ($form.InvokeRequired) {
        $form.BeginInvoke([Action[string]]{ param($text) Add-Log $text }, $message) | Out-Null
        return
    }
    $logBox.AppendText($message + [Environment]::NewLine)
    $logBox.SelectionStart = $logBox.TextLength
    $logBox.ScrollToCaret()
}

$form = New-Object System.Windows.Forms.Form
$form.Text = "YouTube 独立下载器"
$form.Size = New-Object System.Drawing.Size(820, 650)
$form.StartPosition = "CenterScreen"
$form.Font = New-Object System.Drawing.Font("Microsoft YaHei UI", 10)
$form.MinimumSize = New-Object System.Drawing.Size(780, 600)

$urlLabel = New-Object System.Windows.Forms.Label
$urlLabel.Text = "YouTube 链接"
$urlLabel.Location = New-Object System.Drawing.Point(20, 22)
$urlLabel.AutoSize = $true
$form.Controls.Add($urlLabel)

$urlBox = New-Object System.Windows.Forms.TextBox
$urlBox.Location = New-Object System.Drawing.Point(20, 48)
$urlBox.Size = New-Object System.Drawing.Size(760, 30)
$urlBox.Anchor = "Top,Left,Right"
$form.Controls.Add($urlBox)

$modeLabel = New-Object System.Windows.Forms.Label
$modeLabel.Text = "下载类型"
$modeLabel.Location = New-Object System.Drawing.Point(20, 95)
$modeLabel.AutoSize = $true
$form.Controls.Add($modeLabel)

$modeBox = New-Object System.Windows.Forms.ComboBox
$modeBox.DropDownStyle = "DropDownList"
$modeBox.Location = New-Object System.Drawing.Point(20, 120)
$modeBox.Size = New-Object System.Drawing.Size(210, 30)
[void]$modeBox.Items.AddRange(@("视频（MP4）", "音频（MP3）", "字幕（SRT）"))
$modeBox.SelectedIndex = 0
$form.Controls.Add($modeBox)

$qualityLabel = New-Object System.Windows.Forms.Label
$qualityLabel.Text = "视频画质"
$qualityLabel.Location = New-Object System.Drawing.Point(255, 95)
$qualityLabel.AutoSize = $true
$form.Controls.Add($qualityLabel)

$qualityBox = New-Object System.Windows.Forms.ComboBox
$qualityBox.DropDownStyle = "DropDownList"
$qualityBox.Location = New-Object System.Drawing.Point(255, 120)
$qualityBox.Size = New-Object System.Drawing.Size(180, 30)
[void]$qualityBox.Items.AddRange(@("最佳画质", "最高 1080p", "最高 720p", "最高 480p"))
$qualityBox.SelectedIndex = 0
$form.Controls.Add($qualityBox)

$playlistCheck = New-Object System.Windows.Forms.CheckBox
$playlistCheck.Text = "下载整个播放列表"
$playlistCheck.Location = New-Object System.Drawing.Point(470, 118)
$playlistCheck.AutoSize = $true
$form.Controls.Add($playlistCheck)

$cookiesCheck = New-Object System.Windows.Forms.CheckBox
$cookiesCheck.Text = "读取 Chrome 登录状态"
$cookiesCheck.Location = New-Object System.Drawing.Point(470, 145)
$cookiesCheck.AutoSize = $true
$form.Controls.Add($cookiesCheck)

$folderLabel = New-Object System.Windows.Forms.Label
$folderLabel.Text = "保存目录"
$folderLabel.Location = New-Object System.Drawing.Point(20, 175)
$folderLabel.AutoSize = $true
$form.Controls.Add($folderLabel)

$folderBox = New-Object System.Windows.Forms.TextBox
$folderBox.Location = New-Object System.Drawing.Point(20, 200)
$folderBox.Size = New-Object System.Drawing.Size(650, 30)
$folderBox.Anchor = "Top,Left,Right"
$folderBox.Text = [Environment]::GetFolderPath("MyVideos")
$form.Controls.Add($folderBox)

$browseButton = New-Object System.Windows.Forms.Button
$browseButton.Text = "浏览..."
$browseButton.Location = New-Object System.Drawing.Point(685, 198)
$browseButton.Size = New-Object System.Drawing.Size(95, 32)
$browseButton.Anchor = "Top,Right"
$form.Controls.Add($browseButton)

$installButton = New-Object System.Windows.Forms.Button
$installButton.Text = "安装/更新依赖"
$installButton.Location = New-Object System.Drawing.Point(20, 250)
$installButton.Size = New-Object System.Drawing.Size(145, 38)
$form.Controls.Add($installButton)

$downloadButton = New-Object System.Windows.Forms.Button
$downloadButton.Text = "开始下载"
$downloadButton.Location = New-Object System.Drawing.Point(180, 250)
$downloadButton.Size = New-Object System.Drawing.Size(145, 38)
$downloadButton.BackColor = [System.Drawing.Color]::FromArgb(40, 120, 220)
$downloadButton.ForeColor = [System.Drawing.Color]::White
$form.Controls.Add($downloadButton)

$cancelButton = New-Object System.Windows.Forms.Button
$cancelButton.Text = "取消"
$cancelButton.Location = New-Object System.Drawing.Point(340, 250)
$cancelButton.Size = New-Object System.Drawing.Size(100, 38)
$cancelButton.Enabled = $false
$form.Controls.Add($cancelButton)

$statusLabel = New-Object System.Windows.Forms.Label
$statusLabel.Text = "就绪"
$statusLabel.Location = New-Object System.Drawing.Point(465, 260)
$statusLabel.Size = New-Object System.Drawing.Size(315, 25)
$statusLabel.Anchor = "Top,Left,Right"
$form.Controls.Add($statusLabel)

$logBox = New-Object System.Windows.Forms.TextBox
$logBox.Location = New-Object System.Drawing.Point(20, 310)
$logBox.Size = New-Object System.Drawing.Size(760, 285)
$logBox.Anchor = "Top,Bottom,Left,Right"
$logBox.Multiline = $true
$logBox.ScrollBars = "Vertical"
$logBox.ReadOnly = $true
$logBox.BackColor = [System.Drawing.Color]::FromArgb(25, 25, 25)
$logBox.ForeColor = [System.Drawing.Color]::Gainsboro
$logBox.Font = New-Object System.Drawing.Font("Consolas", 9)
$form.Controls.Add($logBox)

$browseButton.Add_Click({
    $dialog = New-Object System.Windows.Forms.FolderBrowserDialog
    $dialog.SelectedPath = $folderBox.Text
    if ($dialog.ShowDialog() -eq "OK") { $folderBox.Text = $dialog.SelectedPath }
})

$installButton.Add_Click({
    $installer = Join-Path $scriptDir "Install-Dependencies.ps1"
    Start-Process powershell.exe -Wait -ArgumentList @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", (Quote-Argument $installer))
    Add-Log "依赖安装程序已结束，请查看安装窗口中的结果。"
})

$cancelButton.Add_Click({
    if ($script:activeProcess -and -not $script:activeProcess.HasExited) {
        $script:activeProcess.Kill()
        Add-Log "已取消下载。"
    }
})

$downloadButton.Add_Click({
    $url = $urlBox.Text.Trim()
    if ($url -notmatch '^https://(www\.|m\.)?(youtube\.com|youtu\.be)/') {
        [System.Windows.Forms.MessageBox]::Show("请输入有效的 YouTube 链接。", "链接无效") | Out-Null
        return
    }
    if ([string]::IsNullOrWhiteSpace($folderBox.Text)) {
        [System.Windows.Forms.MessageBox]::Show("请选择保存目录。", "缺少目录") | Out-Null
        return
    }

    $ytDlp = Find-Executable "yt-dlp" (Join-Path $toolsDir "yt-dlp.exe")
    if (-not $ytDlp) {
        [System.Windows.Forms.MessageBox]::Show("未找到 yt-dlp。请先点击安装/更新依赖按钮。", "缺少依赖") | Out-Null
        return
    }

    New-Item -ItemType Directory -Force -Path $folderBox.Text | Out-Null
    $arguments = @("--no-overwrites", "--newline", "--windows-filenames", "--output", (Join-Path $folderBox.Text "%(title)s [%(id)s].%(ext)s"))
    if (-not $playlistCheck.Checked) { $arguments += "--no-playlist" }
    if ($cookiesCheck.Checked) { $arguments += @("--cookies-from-browser", "chrome") }

    $ffmpegPathFile = Join-Path $toolsDir "ffmpeg-path.txt"
    if (Test-Path $ffmpegPathFile) {
        $arguments += @("--ffmpeg-location", (Get-Content -Raw $ffmpegPathFile).Trim())
    }

    switch ($modeBox.SelectedIndex) {
        0 {
            $height = switch ($qualityBox.SelectedIndex) { 1 { "1080" } 2 { "720" } 3 { "480" } default { $null } }
            if ($height) {
                $format = "bv*[height<=$height][ext=mp4]+ba[ext=m4a]/b[height<=$height][ext=mp4]/bv*[height<=$height]+ba/b"
            } else {
                $format = "bv*[ext=mp4]+ba[ext=m4a]/b[ext=mp4]/bv*+ba/b"
            }
            $arguments += @("--format", $format, "--merge-output-format", "mp4")
        }
        1 { $arguments += @("--format", "ba/b", "--extract-audio", "--audio-format", "mp3", "--audio-quality", "0") }
        2 { $arguments += @("--skip-download", "--write-subs", "--write-auto-subs", "--sub-langs", "zh-Hans,zh-Hant,zh.*,en.*", "--convert-subs", "srt") }
    }
    $arguments += $url

    $startInfo = New-Object System.Diagnostics.ProcessStartInfo
    $startInfo.FileName = $ytDlp
    $startInfo.Arguments = ($arguments | ForEach-Object { Quote-Argument $_ }) -join " "
    $startInfo.UseShellExecute = $false
    $startInfo.RedirectStandardOutput = $true
    $startInfo.RedirectStandardError = $true
    $startInfo.CreateNoWindow = $true

    $process = New-Object System.Diagnostics.Process
    $process.StartInfo = $startInfo
    $process.EnableRaisingEvents = $true
    $process.add_OutputDataReceived({ if ($EventArgs.Data) { Add-Log $EventArgs.Data } })
    $process.add_ErrorDataReceived({ if ($EventArgs.Data) { Add-Log $EventArgs.Data } })
    $process.add_Exited({
        $exitCode = $process.ExitCode
        $form.BeginInvoke([Action]{
            $downloadButton.Enabled = $true
            $cancelButton.Enabled = $false
            $statusLabel.Text = if ($exitCode -eq 0) { "下载完成" } else { "下载失败，退出代码：$exitCode" }
            Add-Log $statusLabel.Text
        }) | Out-Null
    })

    $logBox.Clear()
    Add-Log "开始下载：$url"
    $downloadButton.Enabled = $false
    $cancelButton.Enabled = $true
    $statusLabel.Text = "正在下载..."
    [void]$process.Start()
    $script:activeProcess = $process
    $process.BeginOutputReadLine()
    $process.BeginErrorReadLine()
})

$form.Add_FormClosing({
    if ($script:activeProcess -and -not $script:activeProcess.HasExited) {
        $script:activeProcess.Kill()
    }
})

[void]$form.ShowDialog()
