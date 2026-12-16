# 开发配置与微信恢复说明

这里只保留实际恢复和跨仓库接口。盘符、任务启用状态与恢复顺序以 PCConfig 当前登记和现场回读为准。

## 开发配置恢复

```powershell
# 默认仅核对指定包和附属材料，不改目的地
pwsh -File Restore-DevConfig.ps1 -Archive 'G:\80_Backup\DevConfig\latest.zip' -Destination 'E:\Projects\RecoveryTests\DevConfig' -Json
# 显式提取并核验内部清单及全部文件
pwsh -File Restore-DevConfig.ps1 -Archive 'G:\80_Backup\DevConfig\latest.zip' -Destination 'E:\Projects\RecoveryTests\DevConfig' -Execute -Json
# 非空目标必须明确保留原目录作为同级回滚
pwsh -File Restore-DevConfig.ps1 -Archive 'G:\80_Backup\DevConfig\latest.zip' -Destination 'E:\Projects\RecoveryTests\DevConfig' -Execute -ReplaceExisting -Json
```

这一步只提取到独立目录，不自动导入注册表、重建旧任务、覆盖正在使用的软件配置或恢复登录状态。随后按 PCConfig 当前指南，将 `home`、`appdata-roaming`、`appdata-local`、`extra` 映射到实际机器路径。新用户名、Documents 重定向和盘符变化须使用实际映射，不能直接复制旧账号路径。

FlyingBird 配置位于包内 `appdata-roaming/FlyingBird/FlyingBird`，包括偏好 `shared_preferences.json`、配置 `config.yaml`、`profiles` 和事务一致的 `database.sqlite`。恢复软件配置前由用户先退出客户端，保留目标原件，再按 PCConfig 的实际用户路径映射复制；配置复制不等于登录或联网验收。

全新电脑先安装当前官方 PowerShell、Git、7-Zip 等运行时；恢复 GitHub 登录后，从核实过的 `wlyaaaaa/PCConfig` 当前默认分支取得恢复指南，不假定旧 E 盘目录还存在。软件重装清单位于包内 `_manifests`，只对实际安装且成功导出的工具承诺有记录。不要通配导入旧任务 XML。

若包内有 `_manifests/rclone-remote-binding.json`，只恢复这个非秘密别名选择；先通过凭据所属入口完成授权，不复制未知账户的完整 OAuth 配置：

```powershell
New-Item -ItemType Directory -Path 'E:\Projects\Backups\devconfig-backup\state' -Force | Out-Null
Copy-Item -LiteralPath 'E:\Projects\RecoveryTests\DevConfig\_manifests\rclone-remote-binding.json' -Destination 'E:\Projects\Backups\devconfig-backup\state\rclone-remote-binding.json'
```

新版恢复入口要求同行的 v2 成功回执。老包缺乏这种证据时不伪造回执，也不把 CRC 当成发布哈希；保留老包，优先选择经过验证的新包，必要时由 PCConfig 明确标注证据不足后实施人工旧包恢复。

## 微信原应用恢复

```powershell
# 默认只读预检，不启动或关闭微信，不读取账号
pwsh -File Restore-WeChat.ps1
# 用户自行关闭官方客户端后，显式复制到空目标
pwsh -File Restore-WeChat.ps1 -Execute
# 非空目标先保留 .pre-restore-*，失败自动回滚
pwsh -File Restore-WeChat.ps1 -Execute -ReplaceExisting
# 指定已经人工确认的其他备份介质
pwsh -File Restore-WeChat.ps1 -BackupRoot 'X:\backup\xwechat_files' -Target 'E:\restore\xwechat_files'
```

本地复制核对源、目标完整 SHA-256；存在可携带清单时还必须与它一致。源与目标不得重叠，不接受盘符根目录或路径链重解析跳转。执行时持有源/目标资源锁，并重新核对目标及已知客户端进程。

`COPY_COMPLETE_AWAITING_HUMAN_ACCEPTANCE` 只表示文件复制完成，用户仍需在官方客户端亲自确认目标账号、历史和媒体。在这之前保留备份源和回滚目录。`-DriveOnly` 使用明确远端、当前用户代理并校验复制结果；隔离本地后端测试不等于真实 Google Drive 灾难恢复已经验收。

## 单文件警告与旧副本

配置采集对来源选择集合变化进行整轮重新采集：每轮重新扫描、复制到独立候选目录、导出元数据、重扫复核，默认最多 3 轮。`-CaptureAttempts` 可在 1—10 之间调整；耗尽时保持失败，旧成功指针、G 包和保留策略不变。回执的 `capture_attempt_count`、`capture_max_attempts`、`capture_retry_history` 与 `failure_stage` 给出阶段和增删条目计数，不记录内容。单文件消失若在重采后稳定缺失，仍保留本轮 `source_disappeared` 警告以保护旧包；同路径文件捕获后再修改继续用 `changed_after_capture_count` 说明逐文件快照，不新增全轮失败条件，也不声称同一时刻快照。

Codex 的 `.sqlite-maintenance.lock` 是运行互斥标记，仅按完整相对路径排除；通用缓存、临时目录和文件仍按 `sources.psd1` 的选择策略排除，其他 `*.lock` 继续保留。必需根不存在或真配置不可读仍失败。

PowerToys 的 `appdata-local/Microsoft/PowerToys/settings.json.cli-lock` 与 Typora 的 `appdata-roaming/Typora/Local Storage/leveldb/LOCK` 也是空运行互斥文件，由应用重新创建，无需恢复，按这两个完整路径有意排除。PowerToys 的 `settings.json` 和 Typora 的 LevelDB 数据、CURRENT、MANIFEST 仍照常采集。依据分别是 [PowerToys 官方修复](https://github.com/microsoft/PowerToys/pull/51427)和 [LevelDB 锁文件实现](https://github.com/google/leveldb/blob/main/util/env_windows.cc)。运行回执、包回执及包清单的 `intentional_exclusions` 列出本包采用的 `ExcludeRelativePaths` 策略（可能含通配规则，不表示每条都匹配到现存文件）；这些有意排除项不计入 `skipped_files`。只上传已有包时沿用包回执的策略，旧包未记此字段时为空。

Codex 的 `node_repl/active_execs` 与 `managed-hooks/codex-context/hooks/*/__pycache__` 按完整相对范围排除；REPL 的其他配置、钩子源码、bundle 和 `active-runtime.json` 保留。`OmitEmptyDirectoryRelativePaths` 只登记 `home/.codex/plans`，该范围没有选中文件后代的空目录不进入选择清单；真实计划文件、其祖先和扫描时已知警告路径的祖先仍保留，其他空配置目录照带。真实文件或新钩子包的增删仍触发原有有界重采，不改变 SQLite、重试上限或失败策略。

Antigravity CLI 的运行日志和崩溃日志各按原诊断子目录排除。采集期间写入这些日志不会重启整轮采集，CLI 设置及其它已选配置继续纳入备份。

`SQLiteBackupRelativePaths` 登记的 SQLite 库需要 PATH 中可用的 Python 3 标准库 `sqlite3`。采集用 `DevConfig.Sqlite.py` 在只读连接中建立读事务，再调用 [SQLite 在线备份 API](https://www.sqlite.org/backup.html)，包含已提交的 WAL 内容，排除尚未提交的事务；不会对活动库执行 checkpoint、VACUUM 或修改数据库内容。独立候选切换为无需侧文件的 DELETE 日志模式并执行 `integrity_check`，随后仍核对文件哈希、包清单与压缩包。在线复制使用约 256 MiB 的按需页缓存，复制结束即释放源库读事务。完整检查时，目标连接按独立副本大小申请文件内存映射（受 SQLite 构建上限约束），减少核对索引时对缓存以外页面的反复读取。未映射的部分仍由 SQLite 正常读取和检查。

单库通常最多运行 30 分钟。带整轮时限且源库至少 256 MiB 时，如本轮还能留 20 分钟给打包和发布，正在推进的在线复制可用额外时间，单库总上限为 90 分钟，宿主另留至多 5 秒退出余量。在线复制回调连续 30 秒未见待复制页数下降会中止，宿主的 125 秒空等上限仍只由真实复制进度刷新。完整性检查仍最多安静等待 30 分钟。定时运行的 SQLite 辅助进程若继承了较低的优先级，会恢复到普通优先级。确认忙或锁冲突时仍最多尝试三次。其他超时照实失败，旧成功版本继续可用。

失败运行回执的 `sqlite_diagnostic` 只记录固定阶段、原因、子进程退出码、SQLite 数字码及错误名、操作系统数字码和耗时；不记录数据库内容或原始标准错误。`backup_progress` 保留最后一次安全数字进度（回调次数、SQLite 状态、剩余页、总页和经过毫秒），首次、每隔至少 5 秒及完成时采样；即使父进程超时终止子进程，也可区分尚无回调、复制中和已复制完。父进程同时读取两条输出管道，避免进度输出堵住子进程。进度回调超过期限而被 SQLite 转换为 `SQLITE_INTERRUPT` 时仍归类为超时。诊断补强不代表已经确定历史失败的原因。

只有成功在线备份的库才从包中排除其同名 `-wal`、`-shm`、`-journal`，独立的侧文件形状数据不受影响。运行回执、包回执和清单的 `sqlite_snapshots` 列出库路径、方法和完整性结果，不含数据库正文。SQLite 副本自身是事务一致的；不同库、普通文件和系统导出仍分别采集，`capture_consistency=per_file_verified_not_point_in_time`、`application_consistency=not_proven` 保持原义。源库及其侧文件在扫描和复核间的元数据变化计入 `changed_after_capture_count`，不会要求持续写入的活动库哈希前后相等。验证入口为 `tests/Assert-DevConfigSqliteCapture.ps1` 与 `tests/Assert-LockedSourceResilience.ps1`。

`sources.psd1` 仅精确排除 Claude 的 `file-history`、`debug`、`paste-cache`、`image-cache`、`session-env`、`shell-snapshots`、`usage-data` 子树。官方 [Claude 目录说明](https://code.claude.com/docs/en/claude-directory#application-data) 将它们列为会话检查点、缓存或运行数据；它们不用于恢复配置。settings、skills、agents、commands、plans 与必要来源继续保留，不全局排除 `*.lock`。

开发配置和微信的运行回执区分完整成功、部分成功和失败。防病毒拦截、个别文件不可读、占用、消失或放不下时，继续备份其余文件，按相对路径在 `file_warnings` 记录 `reason`、`error_code`、`stage`。有跳过但完成至少一半时，开发配置报 `complete_with_skipped_files`，微信报 `success_with_skips`，退出码均为 0。跳过超过一半、整包未完成或来源根不可读时失败，保留旧包或旧树。经校验的包和树清单仍用 `status=complete` 表达其中实际文件的验证状态。下一轮自然重试跳过项。

目标复制后消失，须只读匹配本轮同一精确路径的 Defender 1117 成功隔离或移除动作，才能记为 `antivirus_removed`。开发配置的必备目录根须存在且可列出。必备文件无法读取时，从上一份已校验的本机包取同路径文件，核验 SHA-256 后放入新包，在 `file_warnings` 标记 `fallback=previous_package`，计算覆盖时仍按本轮未读计。必备 SQLite 库因占用无法读取时只复用已通过一致性校验的旧快照。上一份缺少可核验的同路径文件、超过一半未读、候选校验不通过或本轮 SQLite 一致性校验失败时保留旧包并退出非零。

警告路径按字面精确匹配，不解释成通配符。微信发布保留该路径上的旧副本；无法沿当前路径携带时，旧树仍保存在明确登记的前代目录里。AV（防病毒）警告从既有成功清单带入下一轮：路径仍不存在时继续保护旧副本，路径重新可读后正常复制，成功后自然清除警告，不建立永久复制排除。普通 `source_disappeared` 只保护本轮，下一轮源根正常但未枚举到该路径时仍按跟源删除处理。本人明确决定删除受 AV 保护的旧副本时，可明确解除对应清单/回执里的警告；本库不新增处理界面。持续出现警告时不清理可恢复的前代，下一轮无文件警告时再恢复原有有界保留。配置包遇文件警告时也暂停旧包清理，因此 `Keep=1` 不会删掉仍包含该文件旧副本的成功包。

树清单的 `verification_scope=selected_files_excluding_file_warnings` 明确表示校验范围。完整性复核和微信 Drive/补传监控采用相同警告范围；云端的旧副本也不因这些排除路径被删除。成功回执、清单、配置包指针和 `Backup-Status.ps1 -Json` 均携带同名字段；命令行文字输出显示路径、错误码和阶段，汇总状态是 `receipts_current_with_file_warnings`。这表示其余文件完成，警告文件没有新的完整性承诺，恢复时先查看清单与旧副本。`Backup-Status.ps1` 遇到有文件警告且回执确认没有跳过文件，显示“完成，有文件警告”。开发配置包按 `sources.psd1` 精确排除 Claude 和 Gemini 的登录票据，登录恢复沿各账号的既有入口。

JSON 清单和回执使用 UTF-8 流式写入与 SHA-256 流式读回校验，避免大清单形成多份完整内存副本；仍在持久刷新临时文件后原子替换，写入或发布失败时保留原文件并清理本轮临时文件。

Defender 动作编号 2/3 对应隔离/移除，依据 [Microsoft MPTHREAT_ACTION 文档](https://learn.microsoft.com/en-us/windows/win32/lwef/mpthreat-action)。验证使用 `tests/Assert-FileWarningResilience.ps1` 的合成目录和故障注入，不使用病毒样本或 EICAR 文件。

微信 Hot/Drive 成功回执的 `payload_names_emitted` 在 `file_warnings` 非空时为 `true`，因为其中输出了文件相对路径；无文件警告时为 `false`。`payload_content_interpreted` 始终保持 `false`。

依据 2026-11-23 北京时间 10:47 本人说的“某几个文件导致的备份问题不属于失败，属于大部分成功，定义改变”，微信运行回执的 `success_with_skips` 表示剩余文件已核验、跳过路径已列出、进程退出 0。跳过超过半数或树校验失败时，保留上一版，进程退出 1。已核验的树清单仍用 `status=complete` 表示清单本身可用，另用 `backup_outcome` 标记覆盖情况。

微信 Drive 与补传监控通过共用 `Get-BackupRcloneWarningFilters` 按字面转义警告路径，保留 `[]`、`{}` 等文件名字符的真实含义。过滤规则统一采用 `--filter` 并固定到来源根，依据 [rclone 官方过滤语法](https://rclone.org/filtering/#pattern-syntax)，健康文件不会因警告路径被当成通配符而漏掉复制或核对。

## 任务、网络和 H 冷备

`Setup-ScheduledTasks.ps1` 只注册开发配置本地/G 热备和微信 G 热备。隐藏启动器优先 PowerShell 7，缺失才回退 5.1，并传递实际业务退出码。只调整现役开发配置本地日备的每日钟点时，用 `Setup-ScheduledTasks.ps1 -TaskName DevConfigBackup-Local -DailyAt <本机钟点>`；保留登录触发和已有任务设置。实际时间、启用状态及下次执行以 Windows 任务计划程序为准。两项 Drive 定时上传已停用，脚本里的手动上传入口仍可按需运行。

DevConfig 隐藏入口持同一输出锁。Local/Hot 最多等待 60 分钟，拿到锁以后才重新采集；只重试真实共享或锁冲突，等满以 `backup_resource_wait_timeout` 失败。手动直接入口默认等待 0 秒，可用 `-ResourceLockWaitSeconds` 指定等待时间。

定时 Local/Hot 在开工后 115 分钟内使用业务预算，给两小时的任务上限留出收尾时间。微信 Hot 使用四小时业务预算。部署同版隐藏入口时用原安装器 `Setup-ScheduledTasks.ps1 -TaskName WeChatBackup-Hot-Daily`，它会把不足四个半小时的有限上限补到四个半小时，保留现有触发时间和启停状态。等锁、卷影创建的重试等待和 SQLite 辅助进程都受剩余预算限制。用尽时业务回执记录失败，已核验的恢复版本继续保留。手动直接入口默认不附加整轮预算。

开发配置在本机和 G 各留两个日期包。`latest.zip` 是最新日期包的硬链接（两个文件名指向同一份数据）。开发配置和微信遇到备份盘放不下的文件，跳过并在运行回执的 `file_warnings` 记录路径，保留已备份的版本。

微信 Hot 仅在创建卷影返回 7、9、10、12 时重试，总共最多 3 次，间隔依次为 120 秒、300 秒；其他返回值及返回 0 但无 ShadowID 立即失败。重试发生在获取 G 锁之前；用尽仍失败，不回退读取实时源。Create 成功后的写日志、读回失败不重试，仍按既有流程清理本任务卷影。Hot 成功回执、`wechat-local-last.json` 运行记录及 `run-history.jsonl` 最终行以 `source_snapshot.create_attempts` 记录总次数、`source_snapshot.create_failed_codes` 记录成功前失败的数字返回值（首次成功为 `[]`）；用尽失败时记录全部失败值，`failure` 保留最后返回值及次数，例如 `backup_vss_create_failed:10_attempts_3`。Drive 不创建卷影，回执不写这些字段；旧回执缺字段仍可消费。

复制中若本轮卷影源消失，业务回执记 `backup_vss_source_snapshot_lost`，旧 G 版本仍可用。清理只处理本轮自己的卷影 ID，只有可靠确认该 ID 已不存在才可清理它的日志。清理出错另记 `vss_cleanup_failure` 并保留先发生的业务失败。

每次运行在 `state/run-history.jsonl` 记录开始和最终摘要，保留最近约 200 行，不记录文件名或内容。`Backup-Status.ps1` 将保留各类任务最近失败；有开始但无最终记录且进程已结束的运行显示为“进程中途结束”，能匹配到对应任务运行时附退出码。最新任务信息被后来运行覆盖时，回读同名任务的结构化事件，以唯一启动及实例 GUID 关联退出码；查询限 6 小时、128 条，日志缺失或关联不明时为 null。历史仅覆盖启用记录以后的运行，不能重建过去已覆盖的原因。

ZIP 上传失败的运行回执保留原 `drive_dated_upload_failed` / `drive_latest_upload_failed`，并在 `drive_diagnostic` 写入固定阶段、dated/latest 类别、`.zip`、rclone 原始退出码、Upload/ServerCopy 模式及现有分类器提取的固定 provider 类别；同一固定诊断进入运行历史，后续成功不会覆盖。不保存 provider 原文、账号或路径；未识别错误归为 `unknown`。这不能追溯此前已丢弃的 provider 细因，也不将后续自然成功解释成已根治历史失败。

微信 Drive 的复制、清理前单向核对、同步和最终双向核对失败时，保留原失败码，并在运行回执和历史的 `drive_diagnostic` 保存固定阶段、rclone 原始退出码及错误类别；失败不推进旧成功回执。经现有凭据过滤、最多 240 字符的错误正文只写本机 `state/wechat-drive-failure-diagnostic.json`，原子覆盖最近一份，并用 `run_id` 绑定本次失败；运行回执仅以 `drive_diagnostic_file` 引用，不将正文放入状态输出或运行历史。诊断文件写入失败记为 `drive_diagnostic_status=write_failed`，仍保留原云端失败。

打包失败的 `pack_diagnostic` 和 rclone 预检返回的 `Diagnostic` 最多保留 240 字符，只隐藏密码、令牌、Authorization/Bearer、URL 的秘密参数及 userinfo 密码；普通账号、邮箱、路径、无秘密 URL 和普通长 ID 原样保留。运行回执写到本机 `state/`，该目录被 Git 排除，不随配置包上传；运行结果的标准输出同样保留凭据过滤。当前 Drive 入口只使用预检的固定错误类别，不保存预检诊断；运行历史仍只记录摘要和上述固定字段。

`Install-WeChatDriveMonitor.ps1` 默认保留已有启用状态，新建默认禁用；显式 `-Enable` 才启用，不自动恢复已经停用的监控。补传以 G 热备为快照，传递 G 路径、回执、远端与限额参数，Hot 写入期间也视为资源忙。监控同时读取 stdout/stderr，超时仅处理自己启动的查询。最终成功依据锁定且验证过的快照与完整远端核对，不是固定容量百分比。禁用监控不等于终止此前已经启动的上传。

所有云端入口使用同一远端 binding 和网络初始化。远端不存在、binding 损坏时失败，不改用“第一个可用账户”。代理关闭时清除旧进程代理变量；命令以实际退出码判定，不把 PowerShell 5.1 包装出的正常 stderr 通知误判为失败。

本项目不直接自动写 H，不解锁或重锁介质。PCConfig 在既有任务或人工可用窗口中使用 `Invoke-CoreRecoveryMaintenance.ps1 -Mode Cold -Execute -Json` 执行 G→H 的 `source_follow_verified_prune`，消费 v2 成功回执并协调 G 生产者锁。微信可携带清单一并复制到 H 树旁。H 不可用表示冷备未执行，不是本次数据已经有新的 H 副本。
