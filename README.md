# Ubuntu 24.04 Cloud Desktop

A browser-accessible Ubuntu XFCE desktop running inside GitHub Codespaces. The environment is designed to be managed from a mobile device or any modern web browser.

**Operating system:** Ubuntu 24.04 LTS  
**Desktop:** XFCE  
**Remote desktop:** TigerVNC + noVNC  
**Default display:** 1280 × 720  
**Browser access port:** 6080

---

## English

### Features

- Ubuntu 24.04 LTS development environment
- XFCE graphical desktop
- Browser-based desktop access through noVNC
- TigerVNC virtual display
- Firefox browser
- Python 3 and pip
- Node.js and npm
- Git, Nano, and common command-line utilities
- C/C++ build tools, CMake, and pkg-config
- GitHub Codespaces port forwarding

### Installed components

| Component | Purpose |
|---|---|
| Ubuntu 24.04 | Base operating system |
| XFCE | Lightweight desktop environment |
| TigerVNC | Virtual display server |
| noVNC | Browser-based VNC client |
| websockify | WebSocket connection for noVNC |
| Firefox | Web browser |
| Python 3 | Python runtime |
| Node.js / npm | JavaScript runtime and package manager |
| Git | Version control |
| GCC / G++ / Make | C and C++ build tools |
| CMake | Build configuration tool |

### Start the desktop

The desktop startup script is:

```bash
.devcontainer/start-desktop.sh
```

It starts the VNC display, XFCE session, and noVNC web client.

### Open the desktop

1. Start or create the GitHub Codespace for this repository.
2. Wait for the container to finish building.
3. Open the **Ports** tab in the Codespaces interface.
4. Find port `6080`.
5. Open the forwarded address in your browser.
6. If prompted, use the noVNC **Connect** button.

The VNC display uses port `5901` internally. The browser connects through noVNC on port `6080`.

### Display resolution

The startup script currently sets the virtual desktop to:

```text
1280x720
```

To change it, edit the `RESOLUTION` value in:

```text
.devcontainer/start-desktop.sh
```

For example:

```bash
RESOLUTION="1600x900"
```

The available resolution depends on the Codespace environment and browser display.

### Run a web application

Bind development servers to `0.0.0.0` so that Codespaces can forward the port.

Example with Python:

```bash
python3 -m http.server 3000 --bind 0.0.0.0
```

Example with Node.js:

```bash
npm install
npm run dev -- --host 0.0.0.0
```

Then open the **Ports** tab and access the forwarded port.

### Useful commands

Check the operating system:

```bash
cat /etc/os-release
```

Check memory:

```bash
free -h
```

Check the desktop display:

```bash
echo "$DISPLAY"
xrandr
```

Check installed runtimes:

```bash
python3 --version
node --version
npm --version
git --version
```

Start Firefox:

```bash
firefox
```

### Project structure

```text
Linux/
├── .devcontainer/
│   └── start-desktop.sh
├── .devcontainer.json
├── Dockerfile
└── README.md
```

### Important notes

- GitHub Codespaces is a development environment, not a permanent VPS.
- A Codespace can stop after inactivity or when usage limits are reached.
- Files stored in the repository workspace are retained according to Codespaces and GitHub storage behavior, but uncommitted changes should always be committed or backed up.
- Keep forwarded ports private unless public access is intentionally required.
- Do not store passwords, API keys, access tokens, or other secrets in this repository.

### Troubleshooting

**Port 6080 is not available**

- Confirm that the desktop startup script is running.
- Check the Codespaces **Ports** tab.
- Make sure port `6080` is forwarded.

**The desktop is not visible**

- Reload the noVNC browser page.
- Press **Connect** in noVNC if the connection is not automatic.
- Check that the VNC and XFCE processes are running.

**The screen size is incorrect**

- Check the `RESOLUTION` value in `.devcontainer/start-desktop.sh`.
- Rebuild the Codespace after changing the Dockerfile.
- Reconnect to noVNC after the environment starts.

---

## فارسی

### معرفی پروژه

این پروژه یک محیط دسکتاپ Ubuntu 24.04 را در GitHub Codespaces اجرا می‌کند. دسکتاپ XFCE از طریق مرورگر و با استفاده از noVNC در دسترس است؛ بنابراین می‌توان بدون نیاز به کامپیوتر، از طریق گوشی نیز به محیط لینوکس متصل شد.

**سیستم‌عامل:** Ubuntu 24.04 LTS  
**محیط دسکتاپ:** XFCE  
**اتصال گرافیکی:** TigerVNC و noVNC  
**وضوح تصویر پیش‌فرض:** 1280×720  
**پورت دسترسی مرورگر:** 6080

### امکانات

- محیط لینوکس Ubuntu 24.04
- دسکتاپ سبک XFCE
- اتصال به دسکتاپ از طریق مرورگر
- سرور نمایش مجازی TigerVNC
- مرورگر Firefox
- زبان برنامه‌نویسی Python و ابزار pip
- محیط Node.js و ابزار npm
- ابزار Git و ویرایشگر Nano
- ابزارهای توسعه C و C++
- ابزارهای Make و CMake
- امکان اجرای پروژه‌های برنامه‌نویسی در Codespaces

### اجزای اصلی

| ابزار | کاربرد |
|---|---|
| Ubuntu 24.04 | سیستم‌عامل اصلی |
| XFCE | محیط دسکتاپ |
| TigerVNC | ایجاد نمایشگر مجازی |
| noVNC | نمایش دسکتاپ در مرورگر |
| websockify | ارتباط مرورگر با VNC |
| Firefox | مرورگر وب |
| Python 3 | اجرای برنامه‌های پایتون |
| Node.js و npm | اجرای پروژه‌های جاوااسکریپت |
| Git | مدیریت نسخه و کد |
| GCC و G++ | کامپایل برنامه‌های C و C++ |
| CMake | مدیریت فرایند ساخت پروژه |

### اجرای دسکتاپ

برای اجرای محیط گرافیکی، اسکریپت زیر استفاده می‌شود:

```bash
.devcontainer/start-desktop.sh
```

این اسکریپت سرویس‌های TigerVNC، دسکتاپ XFCE و noVNC را اجرا می‌کند.

### اتصال از طریق مرورگر

1. مخزن را در GitHub Codespaces باز کنید.
2. منتظر بمانید تا ساخت محیط کامل شود.
3. وارد بخش **Ports** شوید.
4. پورت `6080` را پیدا کنید.
5. نشانی Forward شده را در مرورگر باز کنید.
6. در صورت نمایش صفحه noVNC، روی **Connect** بزنید.

پورت داخلی VNC برابر `5901` است و اتصال مرورگر از طریق پورت `6080` انجام می‌شود.

### تغییر وضوح تصویر

وضوح پیش‌فرض دسکتاپ در فایل زیر تنظیم شده است:

```text
.devcontainer/start-desktop.sh
```

مقدار فعلی:

```bash
RESOLUTION="1280x720"
```

برای تغییر وضوح، مقدار را ویرایش کنید؛ برای نمونه:

```bash
RESOLUTION="1600x900"
```

وضوح قابل استفاده به محیط Codespaces و اندازه صفحه مرورگر بستگی دارد.

### اجرای وب‌سایت یا برنامه

برای اینکه Codespaces بتواند پورت برنامه را Forward کند، برنامه باید روی `0.0.0.0` اجرا شود.

نمونه اجرای سرور Python:

```bash
python3 -m http.server 3000 --bind 0.0.0.0
```

نمونه اجرای پروژه Node.js:

```bash
npm install
npm run dev -- --host 0.0.0.0
```

سپس از بخش **Ports** پورت موردنظر را باز کنید.

### دستورات کاربردی

مشاهده نسخه سیستم‌عامل:

```bash
cat /etc/os-release
```

مشاهده میزان حافظه:

```bash
free -h
```

بررسی نمایشگر گرافیکی:

```bash
echo "$DISPLAY"
xrandr
```

بررسی نسخه ابزارها:

```bash
python3 --version
node --version
npm --version
git --version
```

اجرای Firefox:

```bash
firefox
```

### ساختار پروژه

```text
Linux/
├── .devcontainer/
│   └── start-desktop.sh
├── .devcontainer.json
├── Dockerfile
└── README.md
```

### نکات مهم

- GitHub Codespaces یک محیط توسعه ابری است و VPS دائمی محسوب نمی‌شود.
- ممکن است محیط به دلیل عدم فعالیت یا محدودیت‌های استفاده متوقف شود.
- تغییرات ذخیره‌شده در Workspace مطابق سازوکار ذخیره‌سازی GitHub و Codespaces باقی می‌مانند؛ با این حال، تغییرات مهم را Commit یا پشتیبان‌گیری کنید.
- پورت‌ها را به‌صورت پیش‌فرض Private نگه دارید، مگر اینکه عمداً به دسترسی عمومی نیاز داشته باشید.
- رمز عبور، کلید API و توکن‌های دسترسی را در مخزن قرار ندهید.

### رفع مشکلات رایج

**پورت 6080 نمایش داده نمی‌شود**

- مطمئن شوید اسکریپت اجرای دسکتاپ فعال است.
- بخش **Ports** را بررسی کنید.
- مطمئن شوید پورت `6080` به Codespaces اضافه و Forward شده است.

**دسکتاپ نمایش داده نمی‌شود**

- صفحه noVNC را دوباره بارگذاری کنید.
- در صورت نیاز روی **Connect** بزنید.
- وضعیت اجرای سرویس‌های VNC و XFCE را بررسی کنید.

**وضوح تصویر درست نیست**

- مقدار `RESOLUTION` را در فایل `.devcontainer/start-desktop.sh` بررسی کنید.
- پس از تغییر Dockerfile، محیط Codespaces را Rebuild کنید.
- پس از اجرای مجدد محیط، دوباره به noVNC متصل شوید.

---

## License

No license has been specified for this project yet.
