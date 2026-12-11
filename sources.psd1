@{
    # ============================================================
    # DevConfig 备份源清单（数据，非代码）
    # ~ = $env:USERPROFILE (C:\Users\10979)
    # 注意：psd1 受限语言，数组元素用逗号或换行分隔，不能用分号
    # ============================================================

    # 单个文件（散件 + 密钥配置）
    HomeFiles = @(
        '.gitconfig',
        '.zshrc',
        '.bash_history',
        '.wakatime.cfg',
        '.claude.json',
        '.claude.json.backup',
        '.wslconfig',
        '.condarc',
        '.npmrc'
    )

    # home 下精确文件（保留相对路径）
    HomePreciseFiles = @(
        '.docker\config.json',
        '.docker\daemon.json',
        '.docker\windows-daemon.json',
        '.docker\mcp\config.yaml',
        '.docker\mcp\registry.yaml',
        '.docker\mcp\tools.yaml',
        # Antigravity 桌面版状态与设置（~/.gemini/antigravity 其余是对话、brain、缓存和程序，整体仍排除）
        '.gemini\antigravity\antigravity_state.pbtxt',
        # OpenCode 自定义插件（全局排除名 plugins 会漏掉它）
        '.config\opencode\plugins\huihui-backend.js'
    )

    # home 下精确目录（保留相对路径，避免整目录拷入二进制/缓存/会话）
    # 目录根本身不受 ExcludeDirs/HistoryDirs 名称过滤，用来补回被通用排除名误伤的配置。
    HomePreciseDirs = @(
        '.docker\contexts',
        '.config\opencode',
        # Codex 记忆的扩展笔记（全局排除名 extensions 会漏掉它）
        '.codex\memories\extensions',
        # Antigravity 项目与插件登记（全局排除名 projects、plugins 会漏掉它们）
        '.gemini\config\projects',
        '.gemini\config\plugins'
    )

    # home 下目录（整目录拷入，按 ExcludeDirs/ExcludeFiles 剔除缓存/插件）
    HomeDirs = @(
        '.gnupg',
        '.config',
        '.claude',
        '.codex',
        '.gemini',
        '.cline',
        '.cursor',
        '.lingma',
        '.qoder-cn',
        '.chatlab',
        '.codeg',
        '.copilot',
        '.cagent',
        '.agents'
    )

    # 这台机器的核心 AI 配置与记忆来源；整段消失不能算作「未安装的可选软件」。
    # 其他来源仍可选；已存在却拒绝访问或读取失败也会使采集失败。
    RequiredSources = @(
        'home/.codex',
        'home/.codex/memories/extensions',
        'home/.claude',
        'home/.gemini',
        'home/.gemini/antigravity/antigravity_state.pbtxt',
        'home/.config/opencode'
    )

    # These live databases need SQLite's transaction-aware backup, not raw
    # independent copies of the database and its WAL/SHM/journal files.
    SQLiteBackupRelativePaths = @(
        'home/.codex/*.sqlite',
        'home/.codex/sqlite/codex.db',
        'appdata-roaming/FlyingBird/FlyingBird/database.sqlite'
    )

    # AppData\Roaming 下目录
    AppDataRoamingDirs = @(
        'FlyingBird\FlyingBird\profiles',
        'Code\User',
        'Cursor\User',
        'JetBrains',
        'Apifox',
        'Typora',
        'WhirlwindFX\SignalRgb',
        'GitHub CLI',
        'io.github.clash-verge-rev.clash-verge-rev',
        'obs-studio\basic',
        'obs-studio\plugin_config'
    )

    # AppData\Roaming 下精确文件（保留相对路径）
    AppDataRoamingFiles = @(
        'FlyingBird\FlyingBird\shared_preferences.json',
        'FlyingBird\FlyingBird\config.yaml',
        'FlyingBird\FlyingBird\database.sqlite',
        'Docker\settings-store.json',
        'Docker\features-overrides.json',
        'Docker\locked-directories',
        'Docker Desktop\install-state.json',
        'Docker Desktop\persisted-state.json',
        'Docker Desktop\Preferences',
        'Docker Desktop\window-management.json',
        'Docker Desktop\versions.json',
        'Docker Desktop\notifications.json',
        'obs-studio\global.ini',
        'obs-studio\user.ini',
        # OpenCode 桌面版设置（外观、快捷键、权限、通知）和首次启动标记；不带草稿库、会话布局和缓存
        'ai.opencode.desktop\default.dat',
        'ai.opencode.desktop\opencode.settings'
    )

    # AppData\Local 下目录（精确子目录，避开 GB 级缓存/安装目录）
    AppDataLocalDirs = @(
        'Microsoft\PowerToys',
        'Microsoft\Windows\Fonts',
        'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState',
        'PixPin\Config',
        'finalshell\conn'
    )

    # AppData\Local 下单文件
    AppDataLocalFiles = @(
        'PixPin\LocalStorage.data'
    )

    # 任意绝对路径目录（非 home 下）
    ExtraDirs = @(
        @{ Src = 'E:\Scoop\persist'; Name = 'Scoop-persist' },
        # AIDA64 免安装版：程序和设置同在一个文件夹，整个带上
        @{ Src = 'E:\Tools\AIDA64'; Name = 'AIDA64' }
    )

    # 特殊单文件（相对 home）。凭据文件由 Password Center 独立恢复，
    # 不进入 DevConfig 明文 staging。
    SpecialFiles = @()

    # 始终排除的目录名（robocopy /XD）
    ExcludeDirs = @(
        'plugins', 'jdbc-drivers', 'node_modules', 'npm', 'packages', 'extensions',
        'shared_client', 'antigravity', 'worktrees', 'bin', 'share', 'nlp',
        'cache', 'caches', 'Cache', 'Cache_Data', 'GPUCache', 'DawnCache',
        'blob_storage', 'Crashpad', 'Code Cache', 'CacheStorage', 'Service Worker',
        'Session Storage', 'VideoDecodeStats', 'Shared Dictionary',
        'logs', '.tmp', 'tmp', 'temp', '.git', 'History', 'OcrModel',
        'memory-backup', 'secrets-backup',
        # Live process coordination, not configuration or recovery payload.
        'thread-writer-locks'
    )

    # 始终排除的文件名（robocopy /XF，可重下的大数据文件）
    ExcludeFiles = @(
        '*.tmp',
        '.env', '.env.*',
        'auth.json', 'client_secret.json',
        'geoip.dat', 'geosite.dat', 'Country.mmdb',
        'Cookies', 'Cookies-journal', 'History', 'History-journal',
        'Favicons', 'Favicons-journal', 'Visited Links',
        'Network Persistent State', 'TransportSecurity',
        'Trust Tokens', 'Trust Tokens-journal', 'SharedStorage'
    )

    # Exact live process coordination files, not application configuration.
    # Do not exclude *.lock generally: dependency lockfiles remain recoverable.
    ExcludeRelativePaths = @(
        # App login state belongs in the credential recovery path, not this settings archive.
        'home/.claude/.credentials.json',
        'home/.gemini/oauth_creds.json',
        # Live REPL executions and generated hook bytecode have no recovery value.
        'home/.codex/node_repl/active_execs',
        'home/.codex/managed-hooks/codex-context/hooks/*/__pycache__',
        # Empty SQLite maintenance mutex; it is recreated by the running owner.
        'home/.codex/.sqlite-maintenance.lock',
        # Claude 的文件检查点、缓存、会话环境与调试日志不是恢复配置；
        # 精确排除这些子树，保留 settings、skills、agents、commands 等真实配置。
        'home/.claude/file-history',
        'home/.claude/debug',
        'home/.claude/paste-cache',
        'home/.claude/image-cache',
        'home/.claude/session-env',
        'home/.claude/shell-snapshots',
        'home/.claude/usage-data',
        # Empty runtime mutexes, recreated by their applications; keep settings and DB payloads.
        'appdata-local/Microsoft/PowerToys/settings.json.cli-lock',
        'appdata-roaming/Typora/Local Storage/leveldb/LOCK',
        'appdata-roaming/WhirlwindFX/SignalRgb/QtWebEngine/*/Local Storage/leveldb/LOCK',
        'home/.gemini/antigravity-cli/presence/*.lock',
        # Antigravity CLI's invocation and crash logs are diagnostics, not recovery settings.
        'home/.gemini/antigravity-cli/log',
        'home/.gemini/antigravity-cli/crashes',
        # Codex-managed sandbox executables are ephemeral and intentionally ACL-locked;
        # excluding the exact subtree keeps collection fail-closed for selected sources.
        'home/.codex/.sandbox-bin',
        # AICLI child leases are runtime coordination state, not recoverable configuration.
        'home/.codex/aicli-background-children',
        # Clash Verge holds a byte-range lock on its single-instance guard while running;
        # the zero-length marker is runtime coordination state, not configuration.
        'appdata-roaming/io.github.clash-verge-rev.clash-verge-rev/singleton-instance.lock',
        # Antigravity CLI 的设置与 MCP 连接保留；对话、标注和知识不属于配置。
        'home/.gemini/antigravity-cli/conversations',
        'home/.gemini/antigravity-cli/implicit',
        'home/.gemini/antigravity-cli/annotations',
        'home/.gemini/antigravity-cli/brain',
        'home/.gemini/antigravity-cli/knowledge',
        'home/.gemini/antigravity-cli/conversation_summaries.db',
        'home/.gemini/antigravity-cli/history.jsonl',
        'home/.gemini/antigravity-cli/jetbox_summaries_proto.pb',
        # Codex 对话内容只由 G/H 的 Codex 对话备份负责，不随配置包上云盘
        # （决定：9 月 29 日“Codex 对话不随配置包上云盘”）；设置、技能、扩展记忆和状态库照带。
        'home/.codex/thread-backups',
        'home/.codex/attachments',
        'home/.codex/generated_images',
        'home/.codex/visualizations',
        'home/.codex/dictation-history'
    )

    # Retain real plan files and their ancestors, not empty per-turn scaffolding.
    OmitEmptyDirectoryRelativePaths = @('home/.codex/plans')

    # 历史/对话日志目录名（默认排除；-IncludeHistory 时保留）
    HistoryDirs = @(
        'projects', 'data', 'session-backup*',
        'sessions', 'archived_sessions'
    )

    # 历史数据库文件（默认排除；-IncludeHistory 时保留）
    HistoryFiles = @(
        'logs_2.sqlite*',
        # Codex thread history is conversation history; the Codex conversation
        # backup captures it from a VSS snapshot. Copied live it changes while
        # being hashed and fails the whole DevConfig run.
        'thread_history_*.sqlite*'
    )

    # 自定义计划任务白名单（通配匹配 TaskName）
    ScheduledTaskPatterns = @(
        'AutoDigitalBackupToG', 'AgentsHotMirror-Daily', 'Scripts_AutoPush', 'RAMDisk_Code_Backup',
        'TimeAudit*', 'WeFlow*', 'natpierce*',
        'Cloud', 'GCC', 'ModifyLinkUpdate', 'CleanupOrphanedMillennium'
    )

    # 注册表导出（凭据/会话存在注册表里）
    RegistryExports = @(
        @{ Name = 'env-user'; Key = 'HKCU\Environment' },
        @{ Name = 'env-machine'; Key = 'HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Environment' },
        @{ Name = 'xshell';   Key = 'HKCU\Software\NetSarang' }
    )
}
