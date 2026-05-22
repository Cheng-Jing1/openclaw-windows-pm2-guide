# Windows 开机自启 — 注册任务计划程序
# 作用：用户登录时自动通过 PM2 启动 OpenClaw Gateway

$taskName = "PM2 OpenClaw"
$nodeExe = "D:\NODEJS\node.exe"
$pm2Bin = "C:\Users\HP\AppData\Roaming\npm\node_modules\pm2\bin\pm2"
$configPath = "C:\Users\HP\.openclaw\ecosystem.config.js"
$workingDir = "C:\Users\HP\.openclaw"

# 删除已有任务（如有）
Unregister-ScheduledTask -TaskName $taskName -Confirm:$false -ErrorAction SilentlyContinue

# 创建新任务
$action = New-ScheduledTaskAction -Execute $nodeExe -Argument "$pm2Bin start $configPath" -WorkingDirectory $workingDir
$trigger = New-ScheduledTaskTrigger -AtLogOn -User "HP"
$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable
$principal = New-ScheduledTaskPrincipal -UserId "HP" -LogonType S4U -RunLevel Limited
Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Settings $settings -Principal $principal -Force

Write-Host "Scheduled task '$taskName' created successfully."
