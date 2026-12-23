# 本机环境约束（派活时必须写进子任务指令）

本机是 Windows + Git Bash，装了亿赛通透明加密，且 Maven/npm 指向内网 Nexus。子智能体若不知道这些，会用错读写通道或撞上 403。派活时把本文件的对应条目直接写进任务书。

## 一、亿赛通透明加密（读写通道）

加密范围：`.md` / `.txt` / `.java` 等文档与源码类型；`.json` / `.html` / `.css` / `.ts` / `.vue` / `.sh` 不加密。

| 操作 | 可用 | 不可用 |
|---|---|---|
| 读 | `head -c 99999 "$f"`、`git show <ref>:<path>` | `cat` / `od` / `diff` / `grep`（当唯一依据）/ bash 内建 `read` / Read 工具读密文文件 |
| 写（产出明文） | bash 重定向 `>`、Write / Edit 工具 | `cp` / `python` / `node` / `sed -i` |

硬规则：

1. **判密文用** `tr -dc '\0' < "$f" | wc -c`（>0 即密文）。`od -An -N10` 会漏判 —— 标记从第 12 字节才开始。
2. **写完必须复验**：`tr -dc '\0' < <file> | wc -c` 为 0才算成功。`grep` 读密文不报错、返回空，会给出「已修好」的假象。
3. **Edit/Write 报成功也可能是坏的**（曾出现「前 300 字节明文 + 主体密文」）。发现后从 `~/.workbuddy/file-history/<sessionId>/` 取最新明文快照写回。
4. `head` 在 `.md` 上可用，在 `.java` 上可能拿到密文 —— 不要假设它通用。
5. **`git mv` 过的文件禁用 `sed -i`**（会写出「首行明文 + 主体密文」），改用 Edit / Write。
6. 用户目录（`~/.workbuddy/skills/`、`~/.dsh/skills/`）实测为明文，但**仍要复验**，不要假设。

## 二、依赖源（内网 Nexus 会 403）

- `~/.m2/settings.xml` 指向内网 Nexus（地址以本机 Maven 配置为准），缺依赖时返回 403。
- 绕行：临时用一份指向 Maven Central 的 settings（mirror id 与用户 settings 一致）补齐本地 `~/.m2` 缓存，之后原生命令直接可用；仓库内不要放 settings 覆盖。
- `~/.npmrc` 默认 registry 指向内网 npm-public，同样 403。绕行：`pnpm install --registry=https://registry.npmjs.org/`；装完 lockfile 不含内网地址，后续 `pnpm build` / `pnpm test` 直接可用。

## 三、开发阶段不校验与打包阶段构建冲突

- **开发阶段禁止校验**：多条泳道并行写代码时，各实现泳道只写代码 + 静态自检，**不运行、也不后台提前启动 `mvn compile` / `test-compile` / `test` / typecheck / lint / build**。全量编译、类型检查、构建与测试留到开发完成后的打包 / 集成验证阶段，由编排者统一执行，不每路每波重复跑。规则见 `references/rules/verification-scheduling.md`。
- **后端**：打包阶段同一 Maven 工程一次只跑一条全量命令（`mvn compile` / `test-compile` / `test` 会互抢 `target/` 与共享测试库）；确有并行需要就隔离工作区。target 竞争报错等 20 秒重试一次，不重复并发启动。
- **前端**：打包阶段同一工程也不并发跑多条全量 typecheck / build。`pnpm build` 在已有 `dist/` 时可能被沙箱的 safe-delete 垫片卡住（`spawnSync genie-trash ETIMEDOUT`）。先 `rm -rf dist` 再构建即可。
- 本机 5173 端口被其他进程占用，前端 dev 用别的端口（如 `vite --port 5199`）。
- 测试库与开发库分离（库名、连接与凭据以本机项目配置为准，不写入仓库）。每个测试类用 Flyway clean+migrate 重建测试库。

## 四、验证命令速查

```bash
# 后端全量测试（开发阶段不跑；开发完成后打包 / 集成验证阶段由编排者执行）
cd backend && mvn -B test        # 退出码 0 才算过

# 前端打包验证（开发阶段不跑；打包阶段与后端并发启动，等结果时做文档同步等无关工作）
cd frontend && rm -rf dist && pnpm build && pnpm test

# 明文复验
tr -dc '\0' < <file> | wc -c     # 必须为 0
```
