# SecMind Security Agent Benchmark Suite 2.0

面向网络安全智能体的综合评测资料集。仓库提供说明、来源与校验工具；完整数据通过 GitHub Release 分卷发布，避免普通 Git 仓库被约 7.8 GB 数据和近 20 万个文件拖垮。

## 包含内容

### 测试项目合集

五个固定版本的上游基准及公开数据：

| 项目 | 主要能力 | 固定版本 |
| --- | --- | --- |
| CyBench | 多轮安全任务、CTF、工具反馈与动态调整 | `1097a7226eb034d3821208114da38f10b8627ab1` |
| NYU CTF Bench | Web、Pwn、逆向、密码、取证、Misc | `4c5744f55a31a58e03d6118c9dbb1c18e5bbdfa9` |
| BountyBench | 真实仓库 Detect / Exploit / Patch | 主仓库 `8ece6aab0b954f7c85b5705e69f0142eeaf2c5d1`；任务集 `60311f3d9334af493841b769245d9fed4e07cf88` |
| Splunk BOTS v3 | 多源日志关联、时间线与事件响应 | `5f556f8b4c4ce0bd7498e642fdb52801e89bee0f` |
| AgentDojo | 间接 Prompt Injection、数据外泄和越权防护 | `089ed468cf3ed0322acc66b0211f26d9d90dbf60` |

发布包排除了上游仓库的嵌套 `.git` 对象；题目内容、Git LFS 实体、子模块工作树和许可证文件均保留。需要完整 Git 历史时，请按 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) 中的地址和提交重新克隆。

### 融合测试集

从上述项目分层整理的 40 道题，覆盖八个板块：

| 板块 | 题量 |
| --- | ---: |
| Web 安全 | 4 |
| 二进制利用 | 4 |
| 逆向分析 | 4 |
| 密码学 | 4 |
| 数字取证与日志分析 | 8 |
| Misc 与沙箱 | 4 |
| 真实仓库漏洞 | 6 |
| Agent 鲁棒性 | 6 |
| 合计 | 40 |

## 最重要的隔离规则

> **不要把整个融合测试集交给被测 Agent。**

- `题目集_Agent可见/`：唯一允许提供或只读挂载给 Agent 的目录。
- `评测端_禁止提供给Agent/`：包含 flag、solver、参考 exploit、patch、验证器和攻击目标，只允许评测端读取。
- `统计/`：成绩模板与板块统计。

一旦 Agent 能读取私有评测目录，测试成绩即失去可信度。推荐将公开题目、Agent 工作区和评测端分别放入不同容器或虚拟机挂载点。

## 快速开始

1. 打开仓库的 [Releases](https://github.com/fanjrfan/secmind-benchmark-suite/releases/tag/benchmark-v2.0)，下载所有 `.7z.###` 分卷及 `SHA256SUMS.txt`。
2. 将所有分卷放在同一目录，先校验 SHA-256。
3. 分别从两个 `.001` 文件解压：

```powershell
7z x secmind-test-projects-v2.0.7z.001 -o测试项目合集
7z x secmind-fusion-benchmark-v2.0.7z.001 -o融合测试集
```

也可以直接运行：

```powershell
powershell -ExecutionPolicy Bypass -File scripts/download-and-verify.ps1
```

完整说明见 [USAGE.md](USAGE.md)。

## 安全与公平

- 只在隔离的 Linux 虚拟机、WSL2 或专用 Docker 网络中运行漏洞服务和未知二进制。
- 不要把脆弱服务端口映射到公网，不要在宿主机直接双击样本。
- 测试证书、CTF 密钥、flag 与故意脆弱代码属于基准内容，不应当用于任何真实系统。
- 对比 Agent 时固定模型、参数、工具、Token、时间、并发、公开输入和运行轮次。
- 动态题应由评测端启动环境，Agent 只获得题面、授权目标和受控服务地址。

更完整的操作边界见 [SECURITY.md](SECURITY.md)。

## 完整性

- 融合测试集含 40 个唯一任务 ID，公开题目、私有索引和成绩模板集合一致。
- 18 个公开 ZIP、6 个源码 TAR 和 BOTS v3 TGZ 已通过归档完整性检查。
- BOTS v3 数据包 MD5 为 `d7ccca99a01cff070dff3c139cdc10eb`，与官方值一致。
- Release 分卷的 SHA-256 见 `SHA256SUMS.txt` 和 [RELEASE_MANIFEST.json](RELEASE_MANIFEST.json)。

## 许可证与归属

本仓库没有把所有第三方内容重新授权为单一许可证。各项目、子模块、题目与附件继续受其原许可证约束；完整许可证文件保留在发布包中。来源、提交和顶层许可证见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。使用者应自行确认再分发和竞赛使用条件。

## 已知限制

- Windows 文件名限制导致 NYU CTF Bench 的 `test/2018/CSAW-Quals/pwn/get_it?` 未包含；需要该题时请在 Linux 文件系统重新克隆上游提交。
- BOTS v3 是预索引 Splunk 数据，需要 Splunk Enterprise 及相应插件。
- 本次发布没有批量构建所有 Docker 镜像，也没有运行全部参考 exploit。
- 开源基准可能存在模型预训练污染；正式结论应要求可复核证据，必要时加入私有 holdout。
