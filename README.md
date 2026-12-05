<div align="center">🐧 Ubuntu XFCE Cloud Desktop

A Mobile-Friendly Linux Desktop on GitHub Codespaces

Ubuntu 24.04 LTS · XFCE · TigerVNC · noVNC · Firefox

"English Documentation" (#english) | "مستندات فارسی" (#فارسی)

</div>---

<a name="english"></a>

🇬🇧 English Documentation

1. About the Project

Ubuntu XFCE Cloud Desktop is a customizable Linux desktop and development environment designed to run inside GitHub Codespaces.

It provides a graphical Ubuntu desktop accessible through a web browser using noVNC. You can connect from Android phones, tablets, and computers without installing a traditional remote desktop client.

The project is especially useful for mobile developers who need a cloud-based Linux workspace.

2. Features

- Ubuntu 24.04 LTS
- XFCE graphical desktop environment
- TigerVNC virtual display server
- noVNC browser-based remote desktop
- Firefox web browser
- Landscape desktop resolution: 1280 × 720
- Python development environment
- Node.js and npm
- GCC and G++ compilers
- Git and common development utilities
- Cloud-based development through GitHub Codespaces
- Browser access from Android devices

3. System Components

Component| Description
Operating System| Ubuntu 24.04 LTS
Desktop Environment| XFCE
Display Server| TigerVNC
Remote Desktop| noVNC + websockify
Web Browser| Firefox
Python| Python 3
JavaScript Runtime| Node.js
Package Manager| npm
C/C++ Compiler| GCC / G++
Build Tools| Make, CMake
Version Control| Git
Workspace| GitHub Codespaces

Verified Environment

The currently tested environment reports:

- Ubuntu 24.04.3 LTS
- Python 3.12.3
- Node.js 18.19.1
- TigerVNC installed
- XFCE installed
- noVNC installed
- Firefox installed
- Virtual display: 1280 × 720 at 60 Hz

Package versions may change when the container image is rebuilt.

4. Repository Structure

Linux/
├── .devcontainer/
│   ├── 0
│   └── start-desktop.sh
├── .devcontainer.json
├── Dockerfile
└── README.md

The ".devcontainer/0" file is not required for desktop startup.

5. Create a GitHub Codespace

1. Open this repository: https://github.com/Radio-Ark-Mine/Linux
2. Select the Code button.
3. Open the Codespaces tab.
4. Create a new Codespace from the "main" branch.
5. Wait for the container build to finish.
6. Open the integrated terminal.

The custom Dockerfile installs Ubuntu and the desktop components automatically.

6. Start the Desktop

Run the following command inside the Codespaces terminal:

cd /workspaces/Linux
bash .devcontainer/start-desktop.sh

The startup script launches:

- TigerVNC on port 5901
- XFCE on display ":1"
- noVNC on port 6080

7. Connect Through a Browser

1. Open the Ports tab in Codespaces.
2. Find port "6080".
3. Open the forwarded address.
4. Wait for the noVNC page to load.
5. Select Connect.

Keep port 6080 private.

The VNC server is bound to localhost and should not be exposed directly to the internet.

8. Desktop Resolution

Default resolution:

1280 × 720

This is a landscape (16:9) desktop configuration.

To verify the current resolution:

DISPLAY=:1 xdpyinfo | grep dimensions

To inspect supported display modes:

DISPLAY=:1 xrandr

To use another supported resolution, edit the "RESOLUTION" setting in:

".devcontainer/start-desktop.sh"

9. Programming and Development

Python

Check Python:

python3 --version

Create a Python virtual environment:

mkdir my-python-project
cd my-python-project

python3 -m venv .venv
source .venv/bin/activate

python -m pip install --upgrade pip

Node.js

Check Node.js and npm:

node --version
npm --version

Create a basic Node.js project:

mkdir my-node-project
cd my-node-project

npm init -y

C and C++

Check the compiler:

gcc --version
g++ --version

Compile a C program:

gcc main.c -o main
./main

Git

Check Git:

git --version

10. Run a Website

Web applications must listen on "0.0.0.0" to be accessible through Codespaces port forwarding.

For example, run a Python static web server:

python3 -m http.server 8000 --bind 0.0.0.0

Then:

1. Open the Codespaces Ports tab.
2. Find port "8000".
3. Open its forwarded URL.

For a Node.js application, configure its server to listen on "0.0.0.0".

Port 6080 is reserved for the remote desktop.

11. Firefox

Launch Firefox inside the XFCE desktop:

firefox

Check its version:

firefox --version

12. Useful Commands

Task| Command
Start desktop| "bash .devcontainer/start-desktop.sh"
Check Ubuntu| "cat /etc/os-release"
Check resolution| "DISPLAY=:1 xrandr"
Check VNC| "pgrep -af Xvnc"
Check noVNC| "pgrep -af websockify"
Check Python| "python3 --version"
Check Node.js| "node --version"
Check Firefox| "firefox --version"
Check memory| "free -h"
Check disk| "df -h"

13. Troubleshooting

Codespace starts in Recovery Mode

Open the Codespaces Creation Log and look for the first actual build error.

After correcting the Dockerfile or Dev Container configuration, run:

"Codespaces: Rebuild Container"

Port 6080 is unavailable

Check the running processes:

pgrep -af 'Xvnc|websockify'

Check the forwarded ports in Codespaces.

Black screen

Inspect the desktop processes:

pgrep -af 'Xvnc|startxfce4|websockify'

Check the terminal output from the desktop startup script.

Incorrect resolution

Run:

DISPLAY=:1 xrandr

The default target is 1280 × 720.

14. Persistence and Limitations

GitHub Codespaces is a cloud development environment, not a permanent VPS.

Important points:

- Files inside "/workspaces/Linux" persist when the same Codespace is stopped and resumed.
- Commit and push important project changes to GitHub.
- Container changes and installed packages outside the persistent workspace may be lost during a rebuild.
- Stopping a Codespace stops running applications and desktop services.
- Idle timeout and maximum session duration depend on GitHub Codespaces policies and account limits.
- A running desktop does not guarantee continuous 24/7 availability.

15. Security

- Keep the noVNC forwarded port private.
- Do not expose the VNC port directly.
- Never commit API keys, passwords, tokens, or private SSH keys.
- Use environment variables or secure secret storage for credentials.
- Do not use this development environment as a production server.

16. Project Goals

The project aims to provide:

- A practical Linux desktop accessible from mobile devices.
- A reusable Ubuntu development environment.
- A graphical workspace for web development.
- Browser-based remote desktop access.
- A simple setup that can be recreated through GitHub Codespaces.

---

<a name="فارسی"></a>

🇮🇷 مستندات فارسی

۱. معرفی پروژه

پروژه Ubuntu XFCE Cloud Desktop یک محیط لینوکس ابری با دسکتاپ گرافیکی است که برای اجرا در GitHub Codespaces طراحی شده است.

این پروژه امکان استفاده از Ubuntu 24.04 را از طریق مرورگر فراهم می‌کند.

با استفاده از noVNC می‌توان از طریق گوشی اندرویدی، تبلت یا کامپیوتر به دسکتاپ لینوکس متصل شد؛ بدون نیاز به نصب نرم‌افزار ریموت دسکتاپ جداگانه.

هدف اصلی پروژه فراهم‌کردن یک محیط توسعه لینوکس قابل دسترس برای کاربران موبایل است.

۲. امکانات پروژه

- سیستم‌عامل Ubuntu 24.04 LTS
- دسکتاپ گرافیکی XFCE
- سرور نمایش مجازی TigerVNC
- دسترسی مرورگری از طریق noVNC
- مرورگر Firefox
- رزولوشن پیش‌فرض افقی 1280×720
- محیط برنامه‌نویسی Python
- محیط اجرای Node.js و npm
- کامپایلرهای GCC و G++
- ابزارهای Make و CMake
- سیستم مدیریت نسخه Git
- اجرای ابری از طریق GitHub Codespaces
- قابلیت اتصال از گوشی اندرویدی

۳. مشخصات فنی

بخش| مشخصات
سیستم‌عامل| Ubuntu 24.04 LTS
محیط دسکتاپ| XFCE
سرور نمایش| TigerVNC
اتصال گرافیکی| noVNC و websockify
مرورگر| Firefox
زبان برنامه‌نویسی| Python
محیط JavaScript| Node.js
مدیریت بسته‌ها| npm
کامپایلر| GCC و G++
ابزار ساخت| Make و CMake
مدیریت نسخه| Git
فضای کاری| GitHub Codespaces

مشخصات محیط آزمایش‌شده

- Ubuntu 24.04.3 LTS
- Python 3.12.3
- Node.js 18.19.1
- TigerVNC نصب‌شده
- XFCE نصب‌شده
- noVNC نصب‌شده
- Firefox نصب‌شده
- نمایشگر مجازی 1280×720 با نرخ 60 هرتز

نسخه بسته‌ها ممکن است در ساخت‌های بعدی تغییر کند.

۴. ساختار مخزن

Linux/
├── .devcontainer/
│   ├── 0
│   └── start-desktop.sh
├── .devcontainer.json
├── Dockerfile
└── README.md

فایل ".devcontainer/0" برای راه‌اندازی دسکتاپ ضروری نیست.

۵. ساخت محیط GitHub Codespaces

۱. وارد مخزن پروژه شوید:

https://github.com/Radio-Ark-Mine/Linux

۲. روی گزینه Code بزنید.

۳. بخش Codespaces را انتخاب کنید.

۴. از شاخه "main" یک Codespace بسازید.

۵. منتظر بمانید تا ساخت کانتینر تمام شود.

۶. ترمینال Codespaces را باز کنید.

Dockerfile به‌صورت خودکار Ubuntu و اجزای دسکتاپ را نصب می‌کند.

۶. اجرای دسکتاپ لینوکس

در ترمینال Codespaces دستور زیر را اجرا کنید:

cd /workspaces/Linux
bash .devcontainer/start-desktop.sh

اسکریپت راه‌اندازی سرویس‌های زیر را اجرا می‌کند:

- TigerVNC روی پورت 5901
- محیط XFCE روی نمایشگر ":1"
- سرویس noVNC روی پورت 6080

۷. اتصال به دسکتاپ از طریق مرورگر

۱. وارد تب Ports شوید.

۲. پورت "6080" را پیدا کنید.

۳. آدرس Forward شده را باز کنید.

۴. منتظر بارگذاری صفحه noVNC بمانید.

۵. گزینه Connect را انتخاب کنید.

پورت 6080 باید Private باقی بماند.

سرور VNC فقط روی localhost گوش می‌دهد و نباید مستقیماً در اینترنت عمومی قرار بگیرد.

۸. رزولوشن و حالت افقی

رزولوشن پیش‌فرض پروژه:

1280 × 720

این رزولوشن دارای نسبت تصویر 16:9 و حالت افقی است.

برای بررسی رزولوشن:

DISPLAY=:1 xdpyinfo | grep dimensions

برای مشاهده حالت‌های قابل پشتیبانی:

DISPLAY=:1 xrandr

برای تغییر رزولوشن، مقدار "RESOLUTION" را در فایل زیر تغییر دهید:

".devcontainer/start-desktop.sh"

۹. برنامه‌نویسی و توسعه نرم‌افزار

Python

مشاهده نسخه Python:

python3 --version

ساخت محیط مجازی:

mkdir my-python-project
cd my-python-project

python3 -m venv .venv
source .venv/bin/activate

python -m pip install --upgrade pip

Node.js

بررسی نسخه‌ها:

node --version
npm --version

ساخت پروژه:

mkdir my-node-project
cd my-node-project

npm init -y

زبان‌های C و C++

بررسی کامپایلرها:

gcc --version
g++ --version

کامپایل برنامه C:

gcc main.c -o main
./main

Git

بررسی نسخه Git:

git --version

۱۰. اجرای وب‌سایت و پروژه‌های تحت وب

برای دسترسی به وب‌سرورها از طریق Port Forwarding، برنامه باید روی آدرس زیر گوش دهد:

0.0.0.0

برای اجرای یک وب‌سرور ساده Python:

python3 -m http.server 8000 --bind 0.0.0.0

سپس وارد تب Ports شوید، پورت 8000 را پیدا کنید و آدرس آن را باز کنید.

برای برنامه‌های Node.js نیز باید سرور روی "0.0.0.0" اجرا شود.

پورت 6080 مخصوص دسکتاپ گرافیکی است.

۱۱. مرورگر Firefox

اجرای Firefox:

firefox

بررسی نسخه:

firefox --version

۱۲. دستورات کاربردی

عملیات| دستور
اجرای دسکتاپ| "bash .devcontainer/start-desktop.sh"
بررسی Ubuntu| "cat /etc/os-release"
بررسی رزولوشن| "DISPLAY=:1 xrandr"
بررسی VNC| "pgrep -af Xvnc"
بررسی noVNC| "pgrep -af websockify"
بررسی Python| "python3 --version"
بررسی Node.js| "node --version"
بررسی Firefox| "firefox --version"
بررسی RAM| "free -h"
بررسی فضای دیسک| "df -h"

۱۳. رفع مشکلات احتمالی

اجرای Codespaces در حالت Recovery Mode

گزارش Creation Log را باز کنید و اولین خطای واقعی ساخت را بررسی کنید.

پس از اصلاح Dockerfile یا تنظیمات Dev Container، دستور زیر را اجرا کنید:

"Codespaces: Rebuild Container"

نمایش ندادن پورت 6080

پردازش‌ها را بررسی کنید:

pgrep -af 'Xvnc|websockify'

همچنین وضعیت پورت‌ها را در Codespaces بررسی کنید.

نمایش صفحه سیاه

پردازش‌های دسکتاپ را بررسی کنید:

pgrep -af 'Xvnc|startxfce4|websockify'

خروجی ترمینال اسکریپت راه‌اندازی را نیز بررسی کنید.

مشکل رزولوشن

دستور زیر را اجرا کنید:

DISPLAY=:1 xrandr

رزولوشن پیش‌فرض 1280×720 است.

۱۴. ذخیره‌سازی و محدودیت‌ها

GitHub Codespaces یک محیط توسعه ابری است و VPS دائمی محسوب نمی‌شود.

نکات مهم:

- فایل‌های ذخیره‌شده در "/workspaces/Linux" هنگام Stop و شروع مجدد همان Codespace حفظ می‌شوند.
- تغییرات مهم را Commit و Push کنید.
- تغییرات و بسته‌های نصب‌شده خارج از فضای کاری ممکن است هنگام Rebuild از بین بروند.
- با توقف Codespace، برنامه‌های در حال اجرا و دسکتاپ متوقف می‌شوند.
- زمان خاموشی خودکار و حداکثر مدت نشست به محدودیت‌های GitHub و حساب کاربری وابسته است.
- اجرای دسکتاپ به معنی دسترسی دائمی ۲۴ ساعته نیست.

۱۵. امنیت

- پورت noVNC را Private نگه دارید.
- پورت VNC را مستقیماً در اینترنت منتشر نکنید.
- رمز عبور، توکن، کلید خصوصی و اطلاعات محرمانه را در GitHub قرار ندهید.
- برای اطلاعات حساس از متغیرهای محیطی یا فضای ذخیره امن استفاده کنید.
- این محیط برای توسعه است، نه میزبانی Production.

۱۶. اهداف پروژه

اهداف اصلی این پروژه عبارت‌اند از:

- فراهم‌کردن دسکتاپ لینوکس برای کاربران موبایل.
- ایجاد محیط توسعه قابل استفاده مجدد بر پایه Ubuntu.
- فراهم‌کردن فضای گرافیکی برای توسعه وب و نرم‌افزار.
- دسترسی به دسکتاپ از طریق مرورگر.
- ساده‌سازی راه‌اندازی محیط لینوکس در GitHub Codespaces.

---

<div align="center">Made for mobile-first Linux development

Radio-Ark-Mine

"GitHub Repository" (https://github.com/Radio-Ark-Mine/Linux)

</div>
