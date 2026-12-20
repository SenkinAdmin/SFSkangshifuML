# SFSkangshifuML · 康师傅 4.0 流控一键搭建脚本

> 当前版本：**v4.0-senkin.1**（2026-12-20）  
> 作者：SenkinAdmin ｜ 项目地址：https://github.com/SenkinAdmin/SFSkangshifuML

面向 CentOS 7 x86_64 的流控系统一键部署脚本，自动完成 **OpenVPN + Nginx + PHP 7.4 + MariaDB + dnsmasq + Web 管理后台 + 代理 APP** 的安装与配置。支持 Release 离线包本地安装、在线一键安装、集群负载和在线更新。

## 功能特性

- **一键部署**：自动配置系统环境、数据库、Web 后台、OpenVPN 与守护服务
- **Web 管理后台**：用户、线路、套餐、工单、支付、统计等完整管理功能
- **APP 自动生成**：自定义应用名称、解析地址、代理 KEY，自动反编译、替换并重签名
- **集群负载（孵崽）**：多台服务器共用主控数据库，快速扩展节点
- **在线更新**：后台菜单直接拉取更新包升级 Web 端
- **离线可用**：Release 包内含全部安装文件，解压即可本地安装，无需访问 GitHub
- **环境适配**：自动切换阿里云 yum 镜像，PHP 7.4（remi）安装失败自动回退官方源

## 环境要求

- 系统：**CentOS 7.x x86_64**（7.4 ~ 7.9，推荐 7.9）
- 权限：root
- 配置：1 核 1G 内存以上，磁盘 10GB 以上
- 端口：`1234`（Web 后台）、`1194`（OpenVPN TCP）、`53`（OpenVPN UDP / DNS）、`3306`（MariaDB，仅安装时使用）

> 请提前在云服务商安全组放行以上端口。

---

## 安装方式一：Release 离线包（推荐）

1. 打开 [Releases](https://github.com/SenkinAdmin/SFSkangshifuML/releases) 页面，下载 `SFSkangshifuML-v4.0-senkin.1.zip` 并上传到服务器；
2. 解压并运行：

```bash
unzip SFSkangshifuML-v4.0-senkin.1.zip
cd SFSkangshifuML-v4.0-senkin.1
chmod +x kangml.sh
./kangml.sh
```

压缩包已包含安装所需的全部文件，脚本会优先使用同目录下的本地文件，不依赖 GitHub 下载。

## 安装方式二：在线一键安装

```bash
yum -y install wget curl unzip
wget -N --no-check-certificate "https://raw.githubusercontent.com/SenkinAdmin/SFSkangshifuML/main/kangml.sh"
chmod +x kangml.sh
./kangml.sh
```

## 安装流程

1. 阅读欢迎页，回车继续；
2. 选择功能，直接回车默认 **1 - 全新安装**；
3. 输入授权码：`Senkin`；
4. 选择 yum 安装源，直接回车默认 **阿里云镜像**；
5. 依次填写后台目录、管理员账号、密码、安全码、数据库目录/密码、APP 名称与解析地址（直接回车使用默认值）；
6. 回车开始自动安装，等待完成。

安装完成后，终端会输出后台地址、管理员账号密码、数据库信息与 APP 下载地址，并保存至 `/home/messages.txt`。

---

## 功能菜单

| 选项 | 功能 | 说明 |
| --- | --- | --- |
| 1 | 全新安装 | 安装流控系统、Web 后台、OpenVPN 与代理 APP |
| 2 | 在线更新 | 拉取更新包升级 Web 端 |
| 3 | 集群负载 | 多机共用主控数据库，扩展节点 |
| 4 | 制作代理 APP | 单独重新生成并签名 APK |

## 安装后常用命令

| 命令 | 作用 |
| --- | --- |
| `vpn restart` | 重启全部服务 |
| `vpn stop` / `vpn start` | 停止 / 启动全部服务 |
| `vpn cleanuser` | 清理未激活用户 |
| `shvpn` | 守护进程管理菜单 |
| `port` | 开启 / 关闭端口 |
| `onadmin` / `offadmin` | 解锁 / 锁定后台登录 |
| `systemctl status kangml` | 查看主服务状态 |

---

## 文件说明

| 文件 | 说明 |
| --- | --- |
| `kangml.sh` | 主脚本：安装、更新、集群、APP 菜单 |
| `kangfz` | 集群负载脚本 |
| `kangapp` | APP 制作脚本 |
| `shvpn` | 守护进程管理脚本 |
| `update` | 独立在线更新脚本 |
| `kangml_web.zip` | Web 管理后台程序包 |
| `kangml-update.zip` | Web 端更新包 |
| `bin.zip` | `/bin` 管理命令（`vpn`、`port`、`onadmin`、`offadmin` 等） |
| `res.zip` | 运行资源（服务、守护程序等） |
| `openvpn.zip` | OpenVPN 服务端配置与证书 |
| `signer.zip` | APK 签名工具与专属签名密钥 |
| `kangml.apk` / `apktool.jar` | APP 模板与反编译工具 |
| `ixed.7.4.lin` | PHP 7.4 加密代码运行扩展 |
| `default.conf` / `dnsmasq.conf` | Nginx、dnsmasq 配置模板 |
| `liblz4-*.rpm` / `openvpn-*.rpm` | 系统依赖包 |

---

## 常见问题

**1. 提示“仅支持 CentOS 7 x86_64”**  
脚本依赖 CentOS 7 的 yum、remi 源与 systemd 服务名，请使用 CentOS 7.x x86_64 系统。

**2. 安装过程中下载失败**  
使用 Release 离线包安装可完全避免 GitHub 下载问题；在线安装时可检查服务器与 `raw.githubusercontent.com`、`mirrors.aliyun.com` 的连通性，或通过环境变量指定镜像：`REPO="https://你的镜像地址" ./kangml.sh`。

**3. 安装后打不开后台**  
确认安全组已放行 `1234` 端口，执行 `vpn restart`，并用 `systemctl status nginx php74-php-fpm mariadb` 检查服务状态。

**4. APP 制作失败**  
确认服务器可正常访问外网（`apktool.jar` 首次运行需下载框架资源），可执行 `java -version` 检查 Java 环境。

**5. 如何更新**  
Web 端更新使用菜单 `2 - 在线更新`；脚本更新请重新下载最新 Release 包或 `kangml.sh`。

---

## 更新日志

### v4.0-senkin.1（2026-12-20）

- 首个正式版本发布
- 支持 Release 离线包本地解压安装与在线一键安装
- 支持自定义 APP 名称、解析地址、代理 KEY 并自动重签名
- 适配 CentOS 7 EOL：自动切换阿里云镜像源
- 完善安装校验、下载校验与错误提示
- 服务启动、定时任务、Web 环境与 APP 生成流程全面优化

---

## 免责声明

本项目仅供学习、研究与测试环境使用，请勿用于任何违反当地法律法规的用途。因使用本脚本造成的一切后果由使用者自行承担。
