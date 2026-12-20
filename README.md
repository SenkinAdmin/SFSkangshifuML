# SFSkangshifuML · 康师傅 4.0 流控一键搭建脚本（Senkin 二开重构版）

> 基于 [lingyia/kangml4.0](https://github.com/lingyia/kangml4.0) 进行深度重构与维护  
> 原作者：**凌一**（[github.com/lingyia](https://github.com/lingyia)）｜原版内核：康师傅（kangml.com 2015-2021）  
> 二开 / 维护：[SenkinAdmin](https://github.com/SenkinAdmin) · 项目地址：[SenkinAdmin/SFSkangshifuML](https://github.com/SenkinAdmin/SFSkangshifuML)

面向 CentOS 7 的 OpenVPN 流量控制系统一键搭建脚本：自动部署 **Nginx + PHP 7.4 + MariaDB + OpenVPN + dnsmasq**，带 Web 管理后台、代理 APP 自动生成、在线更新与集群负载功能。

---

## ⚠️ 免责声明

- 本项目**仅供学习、研究与测试环境使用**，请勿用于任何违反当地法律法规的用途。
- 请勿在生产环境直接运行；因使用本脚本造成的一切后果由使用者自行承担。
- 本项目基于原版开源脚本修改，**保留了原作者署名与项目链接**，遵循原作者的版权要求。
- 脚本不会上传任何数据，所有下载均来自本仓库（GitHub Raw）。

---

## ✨ 相比原版的改动

### 品牌与下载源
- 所有脚本内的品牌文案统一为 **Senkin 康师傅流控**，保留原作者署名。
- 所有下载地址统一指向本仓库：`https://raw.githubusercontent.com/SenkinAdmin/SFSkangshifuML/main/`
- 可通过环境变量 `REPO=...` 覆盖仓库地址（自建加速镜像时很方便）。
- 授权码改为 `Senkin`（可通过 `AUTH_CODE=xxx` 覆盖）。
- `signer.zip` 内的 APK 签名密钥已**重新生成**为项目专属密钥（`CN=SFSkangshifuML`），不再使用 AOSP 公共 testkey。

### BUG 修复
| 位置 | 问题 | 修复 |
| --- | --- | --- |
| `kangml.sh` | `/etc/sysctl.conf` 整行被 `#` 注释，`net.ipv4.ip_forward=1` 从未生效，VPN 转发可能异常 | 改为正确的多行 sysctl 配置 |
| `kangml.sh` | 安装 `jre-1.7.0-openjdk`，CentOS 7 仓库无此包，导致整条 `yum install` 全部失败 | 拆分为 `java-1.8.0-openjdk-headless`（失败回退 `java-1.7.0-openjdk`） |
| `kangml.sh` | 菜单 3 / 4 下载 `kangfz.sh`、`kangapp.sh`，仓库中实际文件名为 `kangfz`、`kangapp`，下载 404 且未执行 | 修正文件名并 `bash` 执行，增加下载校验 |
| `kangml.sh` | 检测已安装流控使用 `-f /var/www/html`（目录永远为假） | 改为 `-d` |
| `kangml.sh` | 系统检查判断 `/root/bin/ps`，与真实环境无关 | 改为检查 `curl wget yum systemctl` |
| `kangml.sh` | 定时任务两条任务写在同一行，第二条被注释吃掉；`cron.php` 路径仍是已改名的 `admin` 目录 | 拆成两条 crontab，路径改为自定义后台目录 `$Web` |
| `kangml.sh` | `nginx.repo` 单行写入，yum 无法解析 | 改为标准多行 repo 配置 |
| `kangml.sh` | `mkdir /etc/rate.d/` 在已存在时报错 | 改为 `mkdir -p` |
| `kangml.sh` | 制作 APP 时写死服务器 IP，忽略用户填写的“APP 解析地址” | 使用 `$Appip` |
| `kangml.sh` | 下载文件无校验，失败后仍继续执行并最终提示“搭建成功” | 关键文件下载增加非空校验与明确报错 |
| `kangml.sh` | CentOS 7 已 EOL，官方 `mirror.centos.org` 源失效，启动时 `yum install` 基础依赖全部失败 | 脚本启动即自动把 `CentOS-Base` 切到阿里云镜像并重建缓存，之后再装依赖 |
| `kangml.sh` | PHP 7.4 扩展包清单含大量 remi 仓库中不存在的旧包名（`php74-php-memcache/swoole/phalcon/mcrypt` 等），整条 `yum install` 失败且报错被丢弃，导致 **PHP 完全没装上** | 精简为实际存在的包名；安装失败自动清理缓存并切换 remi 官方源重试；校验 `php74-php-fpm` 安装结果并输出日志 `/tmp/php74_install.log` |
| `kangml.sh` | SourceGuardian 11.4.1 加载器与 PHP 7.4 的 OPcache 在 `php-fpm` 下同时启用会导致子进程 SIGSEGV（Nginx 返回 502 / 50x） | 安装完成后禁用 OPcache，前后台页面均可正常打开 |
| `res.zip`（安装时修正） | `kangml.service` 为 `Type=forking`，但 `/bin/vpn restart` 执行完即退出，systemd 判定服务 `inactive` | 安装时改为 `Type=oneshot` + `RemainAfterExit=yes` |
| `kangml.sh` / `kangapp` | 制作 APP 时只替换 `Kangml` 和旧 IP `118.195.174.185`，而模板 APK 实际应用名为 `极速加速器`、默认地址为 `82.156.8.26:1234`，设置的应用名/解析地址完全不生效，且 APK 内仍残留原作者官网/QQ/群 | 按资源名替换 `app`、`server_host` 等，并替换模板内旧官网、QQ、群信息为本项目地址 |
| `kangapp` | 默认 APP 解析地址赋值给错误变量；APP 输出文件名与脚本提示的 `kangmlapp.apk` 不一致 | 修正变量与输出文件名 |
| 全部脚本 | 明文 `http://` 下载、无超时参数 | 统一 `--no-check-certificate -T 30/60/120`、`-O` 指定文件名 |

---

## 🚀 一键安装

**环境要求：CentOS 7 x86_64（7.4 ~ 7.9），root 权限，建议 1 核 1G 以上。**

```bash
yum -y install wget curl
wget -N --no-check-certificate "https://raw.githubusercontent.com/SenkinAdmin/SFSkangshifuML/main/kangml.sh"
chmod +x kangml.sh
./kangml.sh
```

启动后按提示操作：
1. 阅读欢迎页，回车继续；
2. 选择功能（直接回车默认 **1 - 安装康师傅流控 + APP**）；
3. 输入授权码：`Senkin`；
4. 选择安装源（直接回车默认阿里云镜像）；
5. 依次填写后台后缀、管理员账号密码、安全码、数据库目录/密码、APP 名称与解析地址（均可回车使用默认随机值）；
6. 回车开始全自动安装，等待完成即可。

> 如果 GitHub Raw 访问慢，可把脚本下载到本地后上传服务器，或使用 `REPO="https://你的镜像地址" ./kangml.sh`。

---

## 🧭 功能菜单

| 选项 | 功能 | 说明 |
| --- | --- | --- |
| 1 | 安装康师傅流控 + APP | 全新安装完整流控、Web 后台、OpenVPN 与代理 APP |
| 2 | 在线更新 | 从本仓库拉取 `kangml-update.zip` 覆盖更新 Web 端 |
| 3 | 流控负载（集群） | 下载并运行 `kangfz`，多机共用主控数据库 |
| 4 | 制作代理 APP | 下载并运行 `kangapp`，单独重新生成签名 APK |

安装完成后，终端会输出后台地址、管理员账号密码、数据库地址、APP 下载地址等信息，同时保存到 `/home/messages.txt`。

---

## 📦 安装完成后的常用命令

| 命令 | 作用 |
| --- | --- |
| `vpn restart` | 重启全部服务（OpenVPN / Nginx / MariaDB / PHP 等） |
| `vpn stop` | 停止全部服务 |
| `vpn start` | 启动全部服务 |
| `vpn cleanuser` | 清理未激活用户 |
| `shvpn` | 查看守护脚本菜单（进程守护、日志） |
| `port` | 开启 / 关闭 TCP、UDP 端口 |
| `onadmin` / `offadmin` | 解锁 / 锁定管理后台登录 |
| `systemctl status kangml` | 查看主服务状态 |

默认端口：**1234**（Web 后台）、**1194**（OpenVPN TCP）、**53**（OpenVPN UDP / DNS）、**3306**（数据库，仅安装时需要）。请确认云服务商安全组已放行。

---

## 📁 仓库文件说明

| 文件 | 说明 |
| --- | --- |
| `kangml.sh` | 主安装脚本（一键搭建 / 更新 / 负载 / APP 菜单） |
| `kangfz` | 集群负载（孵崽）脚本：主鸡开启远程数据库、副鸡对接 |
| `kangapp` | 独立 APP 制作脚本：反编译 → 改名/改地址 → 重签名 |
| `shvpn` | OpenVPN / 守护进程管理脚本 |
| `update` | 独立在线更新脚本 |
| `kangml_web.zip` | Web 管理后台源码包（源码已加密） |
| `kangml-update.zip` | Web 端增量更新包 |
| `bin.zip` | `/bin` 下的管理命令（`vpn`、`port`、`onadmin`、`offadmin` 等） |
| `res.zip` | 运行资源（`kangml-service`、`proxy.bin`、`kangml.service` 等） |
| `openvpn.zip` | OpenVPN 服务端配置与证书 |
| `signer.zip` | APK 签名工具与 **本项目专属签名密钥**（`testkey.x509.pem` / `testkey.pk8`） |
| `kangml.apk` / `apktool.jar` | APK 模板与反编译工具 |
| `ixed.7.4.lin` | PHP 7.4 扩展（加密源码运行环境） |
| `default.conf` / `dnsmasq.conf` | Nginx、dnsmasq 配置模板 |
| `liblz4-*.rpm` / `openvpn-2.4.3-*.rpm` | CentOS 7 依赖包 |

---

## ❓ 常见问题

**1. 提示“本脚本仅支持 CentOS 7 x86_64”**  
脚本依赖 CentOS 7 的 yum / remi 源与 systemd 服务名，Debian/Ubuntu 无法直接运行，请重装为 CentOS 7.9 x86_64。

**2. 下载失败 / 安装中途退出**  
检查服务器能否访问 `raw.githubusercontent.com`、`mirrors.aliyun.com`；可修改脚本顶部 `REPO` 为镜像地址，或手动把仓库文件上传到服务器后用本地 HTTP 服务提供。

**3. 搭建完成后打不开后台**  
确认安全组 / 防火墙放行 `1234` 端口，并执行 `vpn restart` 后查看 `systemctl status nginx php74-php-fpm mariadb`。

**4. APP 制作失败**  
确认 `java -version` 可用（脚本会安装 OpenJDK 8），`apktool.jar` 首次运行需下载框架资源，请保证服务器可访问外网；日志可加 `-v` 手动排查。

**5. 如何更新项目**  
后台更新请使用菜单 `2 - 在线更新`；脚本本身更新直接重新下载 `kangml.sh` 即可。修改脚本后若需替换下载源，只需设置环境变量 `REPO`。

---

## 📝 更新日志

### v4.0-senkin.2（2026-12-20）
- 实测 CentOS 7.9 纯净环境完整安装通过（QEMU/KVM 虚拟机）
- 修复 PHP 7.4 包清单错误导致 PHP 完全未安装的问题，并增加 remi 官方源自动回退
- 修复 SourceGuardian 加载器与 OPcache 冲突导致 php-fpm 崩溃的问题
- 修复 `kangml.service` 状态显示 `inactive` 的问题
- 修复制作 APP 时应用名称/解析地址不生效、APK 内残留原作者信息的问题

### v4.0-senkin.1（2026-12-20）
- 基于 `lingyia/kangml4.0` 全量重构并搬运至本仓库
- 全脚本品牌、文案、下载链接替换为 Senkin / 本仓库
- 修复 sysctl、java 安装、脚本文件名、crontab、nginx 源等多处 BUG
- 新增 CentOS 7 环境检测与下载校验
- `signer.zip` 更换为项目专属签名密钥
- 补齐完整 README 文档

---

## 🙏 致谢与版权

- 原版脚本作者：**康师傅**（kangml.com 2015-2021）
- 原版开源脚本作者：**凌一**（[github.com/lingyia/kangml4.0](https://github.com/lingyia/kangml4.0)），感谢其开源与破解修复工作
- 二开重构与维护：[SenkinAdmin](https://github.com/SenkinAdmin)

原版作者要求转载 / Fork 时保留其版权信息与项目出处，本项目已保留原版署名；如果你基于本项目二次修改，也请保留原版与本项目的署名链接。

> 本项目仅用于学习交流，请勿用于任何违法用途。
