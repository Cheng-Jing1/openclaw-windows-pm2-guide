# OpenClaw + PM2 on Windows — Deployment Guide

在 Windows 上使用 PM2 托管 OpenClaw Gateway 的完整方案。

## 问题

OpenClaw 通过 npm 全局安装后，`openclaw.cmd` 是批处理文件。PM2 在 Windows 上会错误地将 `.cmd` 文件当作 Node.js 脚本执行：

```
pm2 start openclaw --name openclaw
```

导致错误：

```
C:\Users\HP\AppData\Roaming\npm\openclaw.cmd:1
@ECHO off
^
SyntaxError: Invalid or unexpected token
```

PM2 执行的是 `node openclaw.cmd` 而不是 `cmd.exe /c openclaw`。

## 解决方案

### 1. 找到真正的 JS 入口

`openclaw.cmd` 最终执行的是 ESM 模块：

```
C:\Users\HP\AppData\Roaming\npm\node_modules\openclaw\openclaw.mjs
```

### 2. ecosystem.config.js

创建 PM2 配置文件，直接指向 `.mjs` 入口，以 `gateway run` 模式启动（后台守护进程，不需要 TTY）：

```javascript
// ecosystem.config.js
module.exports = {
  apps: [{
    name: 'openclaw',
    script: 'C:\\Users\\HP\\AppData\\Roaming\\npm\\node_modules\\openclaw\\openclaw.mjs',
    args: ['gateway', 'run'],
    cwd: 'C:\\Users\\HP\\.openclaw',
    log_date_format: 'YYYY-MM-DD HH:mm:ss Z',
    autorestart: true,
    max_restarts: 10,
    min_uptime: '30s',
    error_file: 'C:\\Users\\HP\\.openclaw\\logs\\pm2-error.log',
    out_file: 'C:\\Users\\HP\\.openclaw\\logs\\pm2-out.log',
    merge_logs: true,
    exec_mode: 'fork',
    env: {
      NODE_ENV: 'production'
    }
  }]
}
```

### 3. 启动

```powershell
cd C:\Users\HP\.openclaw
pm2 start ecosystem.config.js
```

### 4. 查看日志

```powershell
pm2 logs openclaw                  # 实时日志
pm2 logs openclaw --lines 50 --nostream   # 最近 50 行
```

### 5. 常用管理命令

```powershell
pm2 stop openclaw                  # 停止
pm2 restart openclaw               # 重启
pm2 list                           # 查看所有进程
```

## 开机自启

Windows 没有 init system，`pm2 startup` 不可用。使用任务计划程序替代：

```powershell
# 创建登录时自动启动的任务
$action = New-ScheduledTaskAction -Execute "node.exe" `
  -Argument "C:\Users\HP\AppData\Roaming\npm\node_modules\pm2\bin\pm2 start C:\Users\HP\.openclaw\ecosystem.config.js" `
  -WorkingDirectory "C:\Users\HP\.openclaw"
$trigger = New-ScheduledTaskTrigger -AtLogOn -User "HP"
$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable
$principal = New-ScheduledTaskPrincipal -UserId "HP" -LogonType S4U -RunLevel Limited
Register-ScheduledTask -TaskName "PM2 OpenClaw" -Action $action -Trigger $trigger -Settings $settings -Principal $principal -Force
```

任务创建后，每次登录 Windows 时会自动通过 PM2 启动 OpenClaw Gateway。

## 并行消息处理

默认情况下，所有渠道的消息由同一个智能体串行处理。可以为不同渠道创建独立智能体，实现并行处理：

```powershell
# 创建飞书专用智能体
openclaw agents add feishu-agent --bind feishu --non-interactive --workspace "C:\Users\HP\.openclaw\workspace-feishu" --model deepseek/deepseek-v4-flash

# 复制认证配置
Copy-Item "C:\Users\HP\.openclaw\agents\main\agent\auth-profiles.json" "C:\Users\HP\.openclaw\agents\feishu-agent\agent\auth-profiles.json"
Copy-Item "C:\Users\HP\.openclaw\agents\main\agent\auth-state.json" "C:\Users\HP\.openclaw\agents\feishu-agent\agent\auth-state.json"

# 重启 Gateway 加载新配置
pm2 restart openclaw
```

配置后：
- QQ 消息 → `main` 智能体
- 飞书消息 → `feishu-agent` 智能体

两个智能体独立处理，互不阻塞。

## 参考

- [OpenClaw 官方文档](https://docs.openclaw.ai/cli)
- [PM2 文档](https://pm2.io/docs/runtime/overview/)
