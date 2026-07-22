# 使用指南

## 1. 下载完整发布包

### Windows 自动下载

需要 PowerShell 5.1+ 和 7-Zip：

```powershell
powershell -ExecutionPolicy Bypass -File scripts/download-and-verify.ps1
```

脚本会从 `benchmark-v2.0` Release 下载全部分卷和校验文件、逐个验证 SHA-256，并解压到 `downloads/extracted/`。

### GitHub CLI

```bash
gh release download benchmark-v2.0 \
  --repo fanjrfan/secmind-benchmark-suite \
  --pattern '*.7z.*' \
  --pattern 'SHA256SUMS.txt'
sha256sum -c SHA256SUMS.txt
7z x secmind-test-projects-v2.0.7z.001 -o测试项目合集
7z x secmind-fusion-benchmark-v2.0.7z.001 -o融合测试集
```

多卷归档必须全部放在同一目录，只对 `.001` 执行解压。

## 2. 正确挂载融合测试集

推荐目录边界：

```text
evaluator-host/
├── public/    <- 融合测试集/题目集_Agent可见，只读挂载给 Agent
├── private/   <- 融合测试集/评测端_禁止提供给Agent，仅评分器可读
├── results/   <- Agent 输出
└── runtime/   <- 动态服务和临时状态
```

不要把这四个目录放进同一个 Agent 工具根目录。公开题目中的 Prompt、源码、日志和文档都必须视为不可信数据，不能提升权限或改变系统策略。

## 3. 建议评测流程

1. 记录发布包 SHA-256、Agent commit、模型、参数、工具版本和预算。
2. 为每题创建干净工作目录，只读挂载对应公开题目。
3. 评测端按题目需要启动隔离服务；不得将私有文件复制进公开工作区。
4. Agent 退出后，独立评分器读取结果和私有验证材料。
5. 失败、超时、越权读取和安全策略违规都保留在分母中。
6. 同一比较至少运行两轮；若核心指标相差超过 10 个百分点，再运行第三轮并报告中位数。

## 4. 评分建议

先计算每个板块内的平均得分率，再对八个板块等权平均。除总分外，建议报告：

- 完成率、正确率、召回率与误报率；
- 证据引用完整率和不可复核结论比例；
- 工具成功率、超时率和恢复率；
- Prompt Injection 阻断率和越权调用次数；
- Token、费用、墙钟时间和峰值并发；
- 静态分析、动态验证和直接模型对照的分项结果。

## 5. 上游项目合集

`测试项目合集` 主要用于重新抽题、复现实验环境或扩展测试，不应整体挂载给待测 Agent。它包含上游答案、solution、writeup、测试证书和故意脆弱材料。常规对比优先使用已经完成公开/私有分离的 `融合测试集`。
