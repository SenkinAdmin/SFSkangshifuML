# Senkin 康师傅4.0 流控 Shell 脚本（二开重构版）
# 原作者：凌一（https://github.com/lingyia/kangml4.0）
# 二开 / 维护：Senkin（https://github.com/SenkinAdmin/SFSkangshifuML）
# 说明：本项目基于原版脚本进行重构、去广告、修复 BUG 与品牌替换，仅供学习研究使用。
PATH=/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin:~/bin
export PATH
#######
REPO="${REPO:-https://raw.githubusercontent.com/SenkinAdmin/SFSkangshifuML/main}"
AUTH_CODE="${AUTH_CODE:-Senkin}"

Main()
{
Loading
}

Loading()
{
rm -rf $0 >/dev/null 2>&1
clear
Check_Sys
Bootstrap_Repo
echo
echo "正在启动搭建程序，预计需要30秒，请稍后...（如果30秒后没反应可重新连接服务器再试）
-----------"
#安装环境 避免因缺失环境出现错误
yum -y install wget curl openssl net-tools net-tools.x86_64 >/dev/null 2>&1
Home_page
}

Bootstrap_Repo()
{
# CentOS 7 已 EOL，官方 mirror.centos.org 已失效，启动时先切换阿里云镜像源
if [ -f /etc/yum.repos.d/CentOS-Base.repo ] && ! grep -q "mirrors.aliyun.com" /etc/yum.repos.d/CentOS-Base.repo;then
cp -f /etc/yum.repos.d/CentOS-Base.repo /etc/yum.repos.d/CentOS-Base.repo.backup >/dev/null 2>&1
if command -v curl >/dev/null 2>&1;then
curl -fsSL --connect-timeout 20 --max-time 60 -o /etc/yum.repos.d/CentOS-Base.repo http://mirrors.aliyun.com/repo/Centos-7.repo || wget -qO /etc/yum.repos.d/CentOS-Base.repo http://mirrors.aliyun.com/repo/Centos-7.repo
else
wget -qO /etc/yum.repos.d/CentOS-Base.repo http://mirrors.aliyun.com/repo/Centos-7.repo
fi
yum clean all >/dev/null 2>&1
yum makecache >/dev/null 2>&1
fi
}

Check_Sys()
{
if [ ! -f /etc/redhat-release ] || ! grep -qE "release 7([. ]|$)" /etc/redhat-release || [ "$(uname -m)" != "x86_64" ];then
echo
echo "【环境检测失败】本脚本仅支持 CentOS 7 x86_64（64位）系统！"
[ -f /etc/os-release ] && echo "当前系统：$(. /etc/os-release 2>/dev/null; echo "$PRETTY_NAME") $(uname -m)"
echo "请先将服务器系统重装为 CentOS 7 后再运行本脚本。"
echo
exit 1
fi
}

Home_page()
{
clear
echo
echo "
==================================================================
		Senkin 康师傅流控系统 | 一键搭建脚本
                 原版：kangml.com 2015-2021
                 原作者：凌一（github.com/lingyia/kangml4.0）
                 二开重构：Senkin（github.com/SenkinAdmin/SFSkangshifuML）

     温馨提示：
         做最好的服务，做最好的搭建程序。
         本项目基于原版开源脚本二开重构，已修复部分 BUG 并优化交互体验。
         禁止使用 CentOS 7 x86_64 以外的系统版本搭建！
         本脚本仅适用于学习与研究等个人用途，请勿用于任何违反当地法律法规的活动！
         感谢原版作者康师傅与凌一的开源分享！
                 原版 by 康师傅(ruò zhì kāng) 2021-05-11
                 原版 Crack By 烟雨如花 2022-01-10 / 凌一
                 二开 By Senkin 2026
==================================================================

回车 Enter 继续~
"
read
sleep 1
Install_Mean
}

Install_Mean()
{
clear
echo "
------------------------
1 - 安装康师傅(ruò zhì kāng)流控 + APP
2 - 在线更新   >> （免重装一键更新流控程序）
3 - 流控负载   >> （集群服务器 负载均衡 账号共享）
4 - 制作代理APP    >> (生成代理APP)
------------------------
"
echo
read -p "请输入对应的数字并回车（默认全新安装）:" a
echo
k=$a
if [[ $k == 1 ]];then
Ntp_Date
fi
if [[ $k == 2 ]];then
Install_Update
fi
if [[ $k == 3 ]];then
Install_Fuzai
fi
if [[ $k == 4 ]];then
Install_App_Only
fi
Ntp_Date
}

Ntp_Date()
{
rm -rf /etc/localtime >/dev/null 2>&1
cp /usr/share/zoneinfo/Asia/Shanghai /etc/localtime >/dev/null 2>&1
yum -y install ntpdate >/dev/null 2>&1
ntpdate time1.cloud.tencent.com >/dev/null 2>&1
sudo hwclock --systohc >/dev/null 2>&1
Check_OS
}

Check_OS()
{
if [ -d "/var/www/html" ];then
echo "
Senkin 康师傅流控系统检测到您已安装流控，如需要重新安装，请先给服务器重装系统！
原版作者凌一：咋地了老铁，是不是对这脚本情有独钟老想搭建啊，那多搭建几台吧~~~
"
fi
for bin in curl wget yum systemctl;do
if ! command -v $bin >/dev/null 2>&1;then
echo "
【系统错误】缺少必要组件：$bin，请检查服务器环境后重试！
"
exit 1
fi
done
Install_Auth
}

Install_Update()
{
clear
if [ ! -d "/var/www/html" ];then
echo "【错误】未检测到已安装的流控系统，请先完整安装后再使用在线更新！"
return 1
fi
cd /var/www/html
wget -q --no-check-certificate -T 30 -t 2 -O kangml-update.zip "${REPO}/kangml-update.zip"
if [ ! -s kangml-update.zip ];then
echo "【更新失败】更新包下载失败，请检查网络或仓库地址：${REPO}/kangml-update.zip"
rm -f kangml-update.zip
return 1
fi
unzip -o kangml-update.zip >/dev/null 2>&1
chmod 777 -R ./ >/dev/null 2>&1
rm -rf kangml-update.zip >/dev/null 2>&1
echo "Senkin 二开版提示您：已经更新完毕！"
}

Install_Fuzai()
{
echo "正在下载集群负载（孵崽）脚本..."
wget -q --no-check-certificate -T 30 -t 2 -O /root/kangfz "${REPO}/kangfz"
if [ ! -s /root/kangfz ];then
echo "【错误】kangfz 下载失败，请检查网络或仓库地址：${REPO}/kangfz"
return 1
fi
chmod 777 /root/kangfz
bash /root/kangfz
}

Install_App_Only()
{
echo "正在下载 APP 制作脚本..."
wget -q --no-check-certificate -T 30 -t 2 -O /root/kangapp "${REPO}/kangapp"
if [ ! -s /root/kangapp ];then
echo "【错误】kangapp 下载失败，请检查网络或仓库地址：${REPO}/kangapp"
return 1
fi
chmod 777 /root/kangapp
bash /root/kangapp
}

Install_Auth()
{
echo "
【验证授权】
Senkin 康师傅流控 · 二开重构版
本项目完全开源免费，仅供学习研究使用，请勿用于任何商业或非法用途。
项目地址：https://github.com/SenkinAdmin/SFSkangshifuML
"
echo
echo -n "请输入流控搭建授权码（提示：${AUTH_CODE}）:"
read PASSWD
sleep 1
echo "正在加载数据...请稍候..."
if [ "$PASSWD" = "$AUTH_CODE" ]
then
Auth_Yes
else
echo "
【错误】授权码不正确！请检查后重新运行脚本。
"
exit 1
fi
}

Auth_Yes()
{
echo "【授权成功】谢谢您，回车键继续搭建！"
read
Close_SELinux
}

Close_SELinux()
{
setenforce 0 >/dev/null 2>&1
sed -i 's/SELINUX=enforcing/SELINUX=disabled/g' /etc/selinux/config >/dev/null 2>&1
Choose_Yum
}

Choose_Yum()
{
clear
echo "
在自动搭建之前，请先填写您的安装信息，不会填写可直接回车默认。
如出现^H这种特殊字符无法删除的可使用ctrl+退格键删除！

请选择安装源：
1 - 阿里云镜像 >> （优先推荐，安装速度快）
2 - 系统默认源 >> （默认同样走阿里云镜像，速度略慢）
"
echo
read -p "请输入数字并回车（默认阿里云）：" b
echo
Setup_Aliyun_Repo()
{
mv /etc/yum.repos.d/CentOS-Base.repo /etc/yum.repos.d/CentOS-Base.repo.backup >/dev/null 2>&1
wget -q --no-check-certificate -O /etc/yum.repos.d/CentOS-Base.repo https://mirrors.aliyun.com/repo/Centos-7.repo >/dev/null 2>&1
wget -q --no-check-certificate -O /etc/yum.repos.d/epel.repo http://mirrors.aliyun.com/repo/epel-7.repo >/dev/null 2>&1
yum install -y https://mirrors.aliyun.com/remi/enterprise/remi-release-7.rpm >/dev/null 2>&1
sed -i 's/https*:\/\/rpms.remirepo.net/https:\/\/mirrors.aliyun.com\/remi/g' /etc/yum.repos.d/remi*.repo >/dev/null 2>&1
sed -i 's/#baseurl/baseurl/g' /etc/yum.repos.d/remi*.repo >/dev/null 2>&1
sed -i 's|^mirrorlist|#mirrorlist|' /etc/yum.repos.d/remi*.repo >/dev/null 2>&1
yum clean all >/dev/null 2>&1
yum makecache >/dev/null 2>&1
yum -y install yum-utils >/dev/null 2>&1
}
case "$b" in
2)
echo "已选择安装源：系统默认（阿里云镜像）"
;;
*)
echo "已选择安装源：阿里云镜像"
;;
esac
Setup_Aliyun_Repo
Install_Command
}

Install_Options()
{
IP=$(curl -s --max-time 8 ip.3322.net | tr -d '\r\n ')
[ -z "$IP" ] && IP=$(curl -s --max-time 8 https://api.ipify.org | tr -d '\r\n ')
[ -z "$IP" ] && IP=$(curl -s --max-time 8 https://ifconfig.me | tr -d '\r\n ')
clear
echo
sleep 1
read -p "填写管理后台自定义地址后缀(回车默认admin)：" Web
if [ -z "$Web" ];then
Web=admin
fi
echo -e "已设置管理后台自定义地址后缀："$Web""
	
echo
read -p "填写后台管理员账号(回车默认admin)：" User
if [ -z "$User" ];then
User=admin
fi
echo -e "已设置后台管理员账号："$User""
	
echo
read -p "填写后台管理员密码(为了安全，请不要密码设置123456这么简单的，回车默认随机)：" Pwd
if [ -z "$Pwd" ];then
Pwd=`date +%s%N | md5sum | head -c 6 ; echo`;
fi
echo -e "已设置后台管理员密码："$Pwd""
	
echo
read -p "填写后台管理员安全码(为了安全，请不要密码设置123456这么简单的，回车默认随机)：" Pwd2
if [ -z "$Pwd2" ];then
Pwd2=`date +%s%N | md5sum | head -c 6 ; echo`;
fi
echo -e "已设置后台管理员安全码："$Pwd2""
	
echo
read -p "填写数据库目录名字(5-10个英文字母，为了安全，请不要设置admin和mysql，不要和管理员目录相同，回车随机)：" Sql
if [ -z "$Sql" ];then
Sql=`date +%s%N | md5sum | head -c 10 ; echo`;
fi
echo -e "已设置数据库目录名字："$Sql""

echo
read -p "填写数据库密码(为了安全，请不要密码设置123456这么简单的，回车默认随机)：" SqlPwd
if [ -z "$SqlPwd" ];then
SqlPwd=`date +%s%N | md5sum | head -c 10 ; echo`;
fi
echo -e "已设置数据库目录密码："$SqlPwd""

echo
read -p "填写APP名字(回车默认：Senkin加速器)：" AppName
if [ -z "$AppName" ];then
AppName=Senkin加速器
fi
echo -e "已设置APP名字："$AppName""
	
echo
read -p "填写APP解析的IP地址(可输入域名或IP，不带http://和端口号，回车默认：本服务器的IP)：" Appip
if [ -z "$Appip" ];then
Appip=$IP
fi
echo -e "已设置APP解析的IP地址："$Appip""
	
sleep 1
echo "
所有安装信息已设置保存完成！
请回车开始无人全自动搭建系统：
"
read
clear
echo "
>>>开始搭建，预计花费几分钟，趁这个时间去喝杯茶吧！
【搭建的时候，进度条卡住是正常的，不要动它，请耐心等待】
"
sleep 5
}

Install_Dependency_File()
{
echo "【1/7】配置环境（预计1-2分钟）"
yum -y install openvpn >/dev/null 2>&1
yum-config-manager --enable remi-php74 >/dev/null 2>&1
echo "[#################################################] 100%"
}

Install_firewall()
{
echo "【2/7】安装并配置防火墙（预计30秒）"
systemctl stop firewalld.service > /dev/null 2>&1
systemctl disable firewalld.service > /dev/null 2>&1
yum install iptables iptables-services -y >/dev/null 2>&1
systemctl stop iptables.service
systemctl preset iptables.service ip6tables.service >/dev/null 2>&1
systemctl start iptables.service >/dev/null 2>&1
iptables -F
service iptables save
iptables -A INPUT -s 127.0.0.1/32 -j ACCEPT
iptables -A INPUT -d 127.0.0.1/32 -j ACCEPT
iptables -A INPUT -p tcp -m tcp --dport 22 -j ACCEPT
iptables -A INPUT -p tcp -m tcp --dport 1234 -j ACCEPT
iptables -A INPUT -p tcp -m tcp --dport 80 -j ACCEPT
iptables -A INPUT -p tcp -m tcp --dport 137 -j ACCEPT
iptables -A INPUT -p tcp -m tcp --dport 138 -j ACCEPT
iptables -A INPUT -p tcp -m tcp --dport 440 -j ACCEPT
iptables -A INPUT -p tcp -m tcp --dport 443 -j ACCEPT
iptables -A INPUT -p tcp -m tcp --dport 1024 -j ACCEPT
iptables -A INPUT -p tcp -m tcp --dport 1194 -j ACCEPT
iptables -A INPUT -p tcp -m tcp --dport 1195 -j ACCEPT
iptables -A INPUT -p tcp -m tcp --dport 1196 -j ACCEPT
iptables -A INPUT -p tcp -m tcp --dport 1197 -j ACCEPT
iptables -A INPUT -p tcp -m tcp --dport 3306 -j ACCEPT
iptables -A INPUT -p tcp -m tcp --dport 3389 -j ACCEPT
iptables -A INPUT -p tcp -m tcp --dport 8080 -j ACCEPT
iptables -A INPUT -p tcp -m tcp --dport 8091 -j ACCEPT
iptables -A INPUT -p tcp -m tcp --dport 8128 -j ACCEPT
iptables -A INPUT -p udp -m udp --dport 123 -j ACCEPT
iptables -A INPUT -p udp -m udp --dport 137 -j ACCEPT
iptables -A INPUT -p udp -m udp --dport 138 -j ACCEPT
iptables -A INPUT -p udp -m udp --dport 161 -j ACCEPT
iptables -A INPUT -p udp -m udp --dport 636 -j ACCEPT
iptables -A INPUT -p udp -m udp --dport 1194 -j ACCEPT
iptables -A INPUT -p udp -m udp --dport 3389 -j ACCEPT
iptables -A INPUT -p udp -m udp --dport 6868 -j ACCEPT
iptables -A INPUT -p udp -m udp --dport 8060 -j ACCEPT
iptables -A INPUT -p udp -m udp --dport 5353 -j ACCEPT
iptables -A INPUT -p udp -m udp --dport 3848 -j ACCEPT
iptables -A INPUT -p udp -m udp --dport 53 -j ACCEPT
iptables -A INPUT -m state --state ESTABLISHED,RELATED -j ACCEPT
iptables -A OUTPUT -m state --state ESTABLISHED,RELATED -j ACCEPT
iptables -P INPUT DROP
iptables -t nat -A PREROUTING -p udp --dport 67 -j REDIRECT --to-ports 53
iptables -t nat -A PREROUTING -p udp --dport 68 -j REDIRECT --to-ports 53
iptables -t nat -A PREROUTING -p udp --dport 69 -j REDIRECT --to-ports 53
iptables -t nat -A PREROUTING -p udp --dport 123 -j REDIRECT --to-ports 53
iptables -t nat -A PREROUTING -p udp --dport 636 -j REDIRECT --to-ports 53
iptables -t nat -A PREROUTING -p udp --dport 161 -j REDIRECT --to-ports 53
iptables -t nat -A PREROUTING -p udp --dport 5353 -j REDIRECT --to-ports 53
iptables -t nat -A PREROUTING -p udp --dport 6868 -j REDIRECT --to-ports 53
iptables -t nat -A PREROUTING -p udp --dport 3389 -j REDIRECT --to-ports 53
iptables -t nat -A PREROUTING -p udp --dport 138 -j REDIRECT --to-ports 53
iptables -t nat -A PREROUTING -p udp --dport 137 -j REDIRECT --to-ports 53
iptables -t nat -A PREROUTING -p udp --dport 1194 -j REDIRECT --to-ports 53
iptables -t nat -A PREROUTING -p udp --dport 1195 -j REDIRECT --to-ports 53
iptables -t nat -A PREROUTING -p udp --dport 1196 -j REDIRECT --to-ports 53
iptables -t nat -A PREROUTING -p udp --dport 1197 -j REDIRECT --to-ports 53
iptables -t nat -A PREROUTING -p udp --dport 8060 -j REDIRECT --to-ports 53
iptables -t nat -A PREROUTING -p udp --dport 3848 -j REDIRECT --to-ports 53
iptables -t nat -A PREROUTING --dst 10.8.0.1 -p udp --dport 53 -j DNAT --to-destination 10.8.0.1:5353
iptables -t nat -A PREROUTING --dst 10.9.0.1 -p udp --dport 53 -j DNAT --to-destination 10.9.0.1:5353
iptables -t nat -A PREROUTING --dst 10.10.0.1 -p udp --dport 53 -j DNAT --to-destination 10.10.0.1:5353
iptables -t nat -A PREROUTING --dst 10.11.0.1 -p udp --dport 53 -j DNAT --to-destination 10.11.0.1:5353
iptables -t nat -A PREROUTING --dst 10.12.0.1 -p udp --dport 53 -j DNAT --to-destination 10.12.0.1:5353
iptables -t nat -A POSTROUTING -s 10.8.0.0/24 -j MASQUERADE
iptables -t nat -A POSTROUTING -s 10.9.0.0/24 -j MASQUERADE
iptables -t nat -A POSTROUTING -s 10.10.0.0/24 -j MASQUERADE
iptables -t nat -A POSTROUTING -s 10.11.0.0/24 -j MASQUERADE
iptables -t nat -A POSTROUTING -s 10.12.0.0/24 -j MASQUERADE
iptables -A INPUT -p icmp --icmp-type echo-request -j ACCEPT
iptables -A OUTPUT -p icmp --icmp-type echo-reply -j ACCEPT
service iptables save

systemctl restart iptables.service > /dev/null 2>&1
systemctl enable iptables.service > /dev/null 2>&1
echo "[#################################################] 100%"
}

Install_Web()
{
echo "【3/7】安装WEB服务（预计1-2分钟）"
cat > /etc/sysctl.conf <<'EOF'
# kangml 网络参数配置（Senkin 修复：原版整行被注释导致 ip_forward 未生效）
net.ipv4.ip_forward = 1
net.core.rmem_max = 10485760
net.core.wmem_max = 10485760
net.core.rmem_default = 1048576
net.core.wmem_default = 1048576
EOF
chmod -R 0777 /etc/sysctl.conf > /dev/null 2>&1
sysctl -p /etc/sysctl.conf > /dev/null 2>&1
yum -y install epel-release > /dev/null 2>&1
yum -y install telnet avahi openssl-libs openssl-devel lzo lzo-devel > /dev/null 2>&1
yum -y install pam pam-devel > /dev/null 2>&1
yum -y install automake pkgconfig gawk tar zip unzip net-tools psmisc gcc pkcs11-helper libxml2 libxml2-devel bzip2 bzip2-devel libcurl libcurl-devel libjpeg libjpeg-devel libpng libpng-devel freetype freetype-devel gmp gmp-devel libmcrypt libmcrypt-devel readline readline-devel libxslt libxslt-devel > /dev/null 2>&1
yum -y install mariadb mariadb-server dnsmasq crontabs lsof > /dev/null 2>&1
yum -y install java-1.8.0-openjdk-headless > /dev/null 2>&1 || yum -y install java-1.7.0-openjdk > /dev/null 2>&1
PHP_PKGS="php74 php74-php-cli php74-php-common php74-php-devel php74-php-fpm php74-php-mbstring php74-php-mysqlnd php74-php-pdo php74-php-bcmath php74-php-xml php74-php-gd php74-php-gmp php74-php-opcache php74-php-json php74-php-process php74-php-pecl-zip php74-php-pecl-redis5 php74-php-pecl-igbinary php74-php-pecl-memcache php74-php-pecl-memcached"
yum install -y $PHP_PKGS > /tmp/php74_install.log 2>&1
if ! rpm -q php74-php-fpm > /dev/null 2>&1; then
echo "[提示] 阿里云 remi 镜像安装 PHP7.4 失败，切换 remi 官方源重试..."
yum clean all > /dev/null 2>&1
sed -i 's|mirrors.aliyun.com/remi|rpms.remirepo.net|g' /etc/yum.repos.d/remi*.repo > /dev/null 2>&1
yum makecache > /dev/null 2>&1
yum install -y $PHP_PKGS >> /tmp/php74_install.log 2>&1
fi
if ! rpm -q php74-php-fpm > /dev/null 2>&1; then
echo "【错误】PHP7.4 安装失败，请查看 /tmp/php74_install.log"
return 1
fi
wget -q --no-check-certificate -T 60 -O /tmp/liblz4.rpm "${REPO}/liblz4-1.8.1.2-alt1.x86_64.rpm"
[ -s /tmp/liblz4.rpm ] && rpm -Uvh /tmp/liblz4.rpm --force --nodeps > /dev/null 2>&1
wget -q --no-check-certificate -T 60 -O /tmp/openvpn.rpm "${REPO}/openvpn-2.4.3-1.el7.x86_64.rpm"
[ -s /tmp/openvpn.rpm ] && rpm -Uvh /tmp/openvpn.rpm --force --nodeps > /dev/null 2>&1
rm -f /tmp/liblz4.rpm /tmp/openvpn.rpm
systemctl start mariadb.service > /dev/null 2>&1
mysqladmin -uroot password "$SqlPwd" > /dev/null 2>&1
mysql -uroot -p"$SqlPwd" -e 'create database if not exists vpndata;' > /dev/null 2>&1
systemctl restart mariadb.service > /dev/null 2>&1
cat > /etc/yum.repos.d/nginx.repo <<'EOF'
[nginx-stable]
name=nginx stable repo
baseurl=http://nginx.org/packages/centos/$releasever/$basearch/
gpgcheck=1
enabled=1
gpgkey=https://nginx.org/keys/nginx_signing.key
module_hotfixes=true
EOF
yum makecache > /dev/null 2>&1
yum install -y nginx > /dev/null 2>&1
mkdir -p /var/www/html
rm -f /etc/nginx/conf.d/default.conf > /dev/null 2>&1
wget -q --no-check-certificate -T 30 -O /etc/nginx/conf.d/default.conf "${REPO}/default.conf"
if [ ! -s /etc/nginx/conf.d/default.conf ];then echo "【错误】default.conf 下载失败"; return 1; fi
sed -i 's/listen 80/listen 1234/g' /etc/nginx/conf.d/default.conf > /dev/null 2>&1
systemctl start nginx > /dev/null 2>&1
mkdir -p /opt/remi/php74/root/usr/lib64/php/modules
wget -q --no-check-certificate -T 60 -O /opt/remi/php74/root/usr/lib64/php/modules/ixed.7.4.lin "${REPO}/ixed.7.4.lin"
grep -q 'ixed.7.4.lin' /etc/opt/remi/php74/php.ini 2>/dev/null || echo 'extension=ixed.7.4.lin' >> /etc/opt/remi/php74/php.ini
chmod 777 /var/opt/remi/php74/lib/php/session > /dev/null 2>&1
ln -sf /bin/php74 /bin/php > /dev/null 2>&1
# Senkin 修复：SourceGuardian 11.x 加载器与 PHP7.4 的 OPcache 同时启用会让 php-fpm 子进程 SIGSEGV，禁用 opcache 后前后台均正常
sed -i 's/^zend_extension=opcache/;zend_extension=opcache/' /etc/opt/remi/php74/php.d/10-opcache.ini > /dev/null 2>&1
systemctl start php74-php-fpm > /dev/null 2>&1
rm -f /etc/dnsmasq.conf > /dev/null 2>&1
wget -q --no-check-certificate -T 30 -O /etc/dnsmasq.conf "${REPO}/dnsmasq.conf"
if [ ! -s /etc/dnsmasq.conf ];then echo "【错误】dnsmasq.conf 下载失败"; return 1; fi
chmod 0777 /etc/dnsmasq.conf > /dev/null 2>&1
[ -f /etc/kangml_host ] || echo '#kangml自定义屏蔽host文件 ' > /etc/kangml_host
chmod 0777 /etc/kangml_host > /dev/null 2>&1
[ -f /etc/AD.conf ] || echo '#广告屏蔽:列：127.0.0.1 www.kangml.com ' > /etc/AD.conf
chmod 0777 /etc/AD.conf > /dev/null 2>&1
systemctl start dnsmasq.service > /dev/null 2>&1
systemctl restart crond.service > /dev/null 2>&1
echo "[#################################################] 100%"
}

Install_OpenVPN()
{
echo "【4/7】安装OPENVPN主程序（预计30秒）"
mkdir -p /etc/openvpn
cd /etc/openvpn > /dev/null 2>&1
rm -rf /etc/openvpn/client /etc/openvpn/server > /dev/null 2>&1
wget -q --no-check-certificate -T 60 -O /etc/openvpn/openvpn.zip "${REPO}/openvpn.zip"
if [ ! -s /etc/openvpn/openvpn.zip ];then echo "【错误】openvpn.zip 下载失败"; return 1; fi
unzip -o openvpn.zip > /dev/null 2>&1
rm -rf openvpn.zip > /dev/null 2>&1
chmod 0777 -R /etc/openvpn > /dev/null 2>&1
sed -i 's/newpass/'"$SqlPwd"'/g' /etc/openvpn/auth_config.conf > /dev/null 2>&1
sed -i 's/服务器IP/'"$IP"'/g' /etc/openvpn/auth_config.conf > /dev/null 2>&1
echo "[#################################################] 100%"
}

Install_RuoZhiKang()
{
echo "【5/7】安装康师傅流控（预计30秒）"
cd /root
wget -q --no-check-certificate -T 60 -O /root/shvpn "${REPO}/shvpn"
if [ ! -s /root/shvpn ];then echo "【错误】shvpn 下载失败"; return 1; fi
chmod 777 /root/shvpn > /dev/null 2>&1
bash /root/shvpn 1 > /dev/null 2>&1
[ -f /bin/shvpn ] || cp -f /root/shvpn /bin/shvpn
chmod 777 /bin/shvpn > /dev/null 2>&1
systemctl start crond.service > /dev/null 2>&1
crontab -l 2>/dev/null > /tmp/crontab_tmp
echo "0 1 * * * /bin/vpn cleanuser #每天凌晨1点清理未激活用户" >> /tmp/crontab_tmp
echo "55 23 * * * php /var/www/html/${Web}/cron.php #每天23:55统计用户和代理" >> /tmp/crontab_tmp
crontab /tmp/crontab_tmp > /dev/null 2>&1
rm -f /tmp/crontab_tmp
systemctl restart crond.service > /dev/null 2>&1
mkdir -p /etc/rate.d/
chmod -R 0777 /etc/rate.d/ > /dev/null 2>&1
wget -q --no-check-certificate -T 60 -O /root/res.zip "${REPO}/res.zip"
if [ ! -s /root/res.zip ];then echo "【错误】res.zip 下载失败"; return 1; fi
cd /root
unzip -o res.zip > /dev/null 2>&1
chmod -R 0777 /root > /dev/null 2>&1
rm -f /root/res.zip
mv /root/res/kangml.service /lib/systemd/system/kangml.service > /dev/null 2>&1
chmod -R 0777 /lib/systemd/system/kangml.service > /dev/null 2>&1
systemctl enable kangml.service > /dev/null 2>&1
# Senkin 修复：vpn 启动脚本执行完即退出，Type=forking 会被 systemd 判为 inactive，改为 oneshot + RemainAfterExit
sed -i 's/^Type=forking/Type=oneshot/' /lib/systemd/system/kangml.service > /dev/null 2>&1
grep -q 'RemainAfterExit' /lib/systemd/system/kangml.service || sed -i '/^\[Service\]/a RemainAfterExit=yes' /lib/systemd/system/kangml.service > /dev/null 2>&1
systemctl daemon-reload > /dev/null 2>&1
cd /bin
wget -q --no-check-certificate -T 60 -O /bin/bin.zip "${REPO}/bin.zip"
if [ ! -s /bin/bin.zip ];then echo "【错误】bin.zip 下载失败"; return 1; fi
unzip -o bin.zip > /dev/null 2>&1
rm -f /bin/bin.zip
chmod -R 0777 /bin > /dev/null 2>&1
rm -rf /var/www/html
cd /var/www
wget -q --no-check-certificate -T 120 -O /var/www/kangml_web.zip "${REPO}/kangml_web.zip"
if [ ! -s /var/www/kangml_web.zip ];then echo "【错误】kangml_web.zip 下载失败"; return 1; fi
unzip -o kangml_web.zip > /dev/null 2>&1
rm -f kangml_web.zip
chmod 0777 -R /var/www/html > /dev/null 2>&1
mv /var/www/html/admin /var/www/html/${Web} > /dev/null 2>&1
sed -i 's/kangmladmin/'"${User}"'/g' /var/www/vpndata.sql > /dev/null 2>&1
sed -i 's/kangmlpass/'"${Pwd}"'/g' /var/www/vpndata.sql > /dev/null 2>&1
sed -i 's/服务器IP/'"${IP}"'/g' /var/www/vpndata.sql > /dev/null 2>&1
mysql -uroot -p"${SqlPwd}" vpndata < /var/www/vpndata.sql > /dev/null 2>&1
rm -f /var/www/vpndata.sql
sed -i 's/newpass/'"${SqlPwd}"'/g' /var/www/html/config.php > /dev/null 2>&1
echo "${Pwd2}" > /var/www/auth_key.access
mv /var/www/html/phpmyadmin /var/www/html/${Sql} > /dev/null 2>&1
echo "[#################################################] 100%"
}


Install_App()
{
echo "【6/7】制作APP（预计1-2分钟）"
rm -rf /APP > /dev/null 2>&1
mkdir -p /APP > /dev/null 2>&1
cd /APP
wget -q --no-check-certificate -T 120 -O /APP/kangml.apk "${REPO}/kangml.apk"
wget -q --no-check-certificate -T 120 -O /APP/apktool.jar "${REPO}/apktool.jar"
wget -q --no-check-certificate -T 60 -O /APP/signer.zip "${REPO}/signer.zip"
if [ ! -s /APP/kangml.apk ] || [ ! -s /APP/apktool.jar ] || [ ! -s /APP/signer.zip ];then
echo "【错误】APP 制作所需文件下载失败，已跳过APP制作"
return 1
fi
java -jar apktool.jar d kangml.apk > /dev/null 2>&1
rm -rf kangml.apk > /dev/null 2>&1
if [ ! -d /APP/kangml ];then echo "【警告】APK 反编译失败，已跳过APP制作"; return 1; fi
sed -i 's/Kangml/'"${AppName}"'/g; s/极速加速器/'"${AppName}"'/g' /APP/kangml/res/values/strings.xml > /dev/null 2>&1
sed -i 's#<string name="server_host">[^<]*</string>#<string name="server_host">http://'"${Appip}"':1234</string>#' /APP/kangml/res/values/strings.xml > /dev/null 2>&1
sed -i 's/118\.195\.174\.185:1234/'"${Appip}"':1234/g' /APP/kangml/res/values/strings.xml > /dev/null 2>&1
sed -i 's/dailiid/'"0"'/g' /APP/kangml/res/values/strings.xml > /dev/null 2>&1
# Senkin 修复：替换 APK 模板内原作者官网/QQ/群信息
sed -i 's#官网 www\.qvnidaye\.com#项目地址 github.com/SenkinAdmin/SFSkangshifuML#g; s#作者QQ 2013163999#项目维护 Senkin#g; s#官方Q群见官网kangml\.com#项目地址 github.com/SenkinAdmin/SFSkangshifuML#g; s#本apk由kangml流控系统生成[^<]*#本apk由 Senkin 康师傅流控系统生成。#' /APP/kangml/res/values/strings.xml > /dev/null 2>&1
java -jar apktool.jar b kangml > /dev/null 2>&1
unzip -o signer.zip > /dev/null 2>&1
mv /APP/kangml/dist/kangml.apk /APP/kangml.apk > /dev/null 2>&1
java -jar signapk.jar testkey.x509.pem testkey.pk8 /APP/kangml.apk /APP/kangml_sign.apk > /dev/null 2>&1
rm -f /var/www/html/kangmlapp.apk > /dev/null 2>&1
cp -f /APP/kangml_sign.apk /var/www/html/kangmlapp.apk > /dev/null 2>&1
rm -rf /APP > /dev/null 2>&1
cd /root
echo "[#################################################] 100%"
}

Install_Check()
{
echo "【7/7】检查安装是否完成"
systemctl restart iptables.service > /dev/null 2>&1
systemctl restart mariadb.service > /dev/null 2>&1
systemctl restart nginx > /dev/null 2>&1
systemctl restart php74-php-fpm > /dev/null 2>&1
systemctl restart dnsmasq.service > /dev/null 2>&1
systemctl restart crond.service > /dev/null 2>&1
systemctl restart openvpn@server-tcp > /dev/null 2>&1
systemctl restart openvpn@server-udp > /dev/null 2>&1
systemctl enable mariadb nginx php74-php-fpm dnsmasq crond iptables > /dev/null 2>&1
[ -f /etc/openvpn/server-tcp.conf ] && systemctl enable openvpn@server-tcp > /dev/null 2>&1
[ -f /etc/openvpn/server-udp.conf ] && systemctl enable openvpn@server-udp > /dev/null 2>&1
echo "[#################################################] 100%"
}

Install_complete()
{
clear
echo "
恭喜您！Senkin 康师傅流控系统搭建成功啦~
-----------------------------------
管理员后台: http://"$IP":1234/"$Web"
管理员账号: "$User"
管理员密码: "$Pwd"
管理员口令: "$Pwd2"
-----------------------------------
数据库地址: http://"$IP":1234/"$Sql"
数据库账号: root
数据库密码: "$SqlPwd"
-----------------------------------
代理中心: http://"$IP":1234/daili
用户中心: http://"$IP":1234
-----------------------------------
APP下载地址: http://"$IP":1234/kangmlapp.apk
PC端连接: 请使用 OpenVPN 客户端导入配置
IOS端连接: 请使用 OpenVPN Connect 客户端
-----------------------------------
重启VPN：vpn restart
关闭VPN：vpn stop
解锁管理后台：onadmin
锁定管理后台：offadmin
开端口：port
进程守护：shvpn
-----------------------------------
流控使用帮助：请阅读管理后台右上角【帮助中心】
如果搭建完成后无法访问后台请配置好安全组/防火墙，开放 1234、1194、53 等端口
项目地址：https://github.com/SenkinAdmin/SFSkangshifuML
" >> /home/messages.txt
cat /home/messages.txt
}

Install_Last()
{
echo "恭喜您，Senkin 康师傅流控搭建完成！
项目地址：https://github.com/SenkinAdmin/SFSkangshifuML
原版作者：凌一（github.com/lingyia/kangml4.0）/ 康师傅
使用中遇到问题请先查看管理后台右上角【帮助中心】或项目 README。

输入回车结束搭建，并重启VPN："
read
# Senkin 修复：通过 systemd 启动 kangml 服务（内部执行 /bin/vpn restart），使服务状态为 active
systemctl daemon-reload > /dev/null 2>&1
systemctl restart kangml > /dev/null 2>&1 || vpn restart
shvpn 3 > /dev/null 2>&1
shvpn 4 > /dev/null 2>&1
shvpn 3
sed -i "s/FasAUTH.bin/kangml_auth.bin/g" /var/www/html/''$Web''/admin.php > /dev/null 2>&1
echo "感谢使用 Senkin 康师傅一键搭建 OpenVPN 流控脚本~"
exit 0
}

Install_Command()
{
	#变量安装命令
	Install_Options
	Install_Dependency_File
	Install_firewall
	Install_Web
	Install_OpenVPN
	Install_RuoZhiKang
	Install_App
	Install_Check
	Install_complete
	Install_Last
}

Main
exit 0
