# Практика по Nginx — версия для нативного Windows

## Что отличается от Linux-версии
- Установка через `.ps1` вместо `apt`
- Нет модуля `image_filter` -> PNG поворачивается заранее скриптом
  `rotate_images.ps1` (через .NET System.Drawing), а не "на лету"
- Демон логов переписан на PowerShell (`log_daemon.ps1`), автоперезапуск
  через службу Windows (NSSM) вместо systemd
- `/info.php` проксируется на Apache из **XAMPP**, а не отдельный apt-пакет

## Порядок действий

1. **Установка Nginx** (пункт 1). PowerShell от администратора:
   ```powershell
   Set-ExecutionPolicy Bypass -Scope Process -Force
   .\scripts\01_install.ps1
   ```
   Для `/info.php`: поставь XAMPP (https://www.apachefriends.org/),
   в XAMPP Control Panel смени порт Apache на 8080 (Config -> httpd.conf -> `Listen 8080`),
   в `htdocs\info.php` положи:
   ```php
   <?php phpinfo(); ?>
   ```

2. **Репозиторий** (пункт 1) — так же, через Git:
   ```powershell
   git init
   git add .
   git commit -m "nginx practice windows"
   git remote add origin <ссылка-на-репозиторий>
   git push -u origin main
   ```

3. **Сайт, reverse proxy, картинки** (пункты 2-4)
   - Положи файлы в `html\files\track.mp3`, `html\images\sample.jpg`, `html\images\sample.png`
   - Открой `nginx-config\mysite.conf`, поправь `backend_app`, `/secondserver`
   - Запусти:
     ```powershell
     .\scripts\02_deploy_config.ps1
     ```
     (сам скопирует сайт, конфиг, подключит его в nginx.conf, повернёт PNG и сделает reload)

4. **DNS + HTTPS** (пункт 5)
   - Регистрация на noip.com и A-запись — так же через сайт, ОС тут не важна
   - Сертификат Let's Encrypt на Windows проще всего получить через **win-acme**
     (https://www.win-acme.com/) — он сам умеет встраиваться в Nginx:
     ```powershell
     wacs.exe --target manual --host your-domain.ddns.net --store pemfiles --pemfilespath C:\nginx\ssl
     ```
   - Положи полученные `fullchain.pem` / `privkey.pem` в `C:\nginx\ssl\`
     (пути уже прописаны в `mysite.conf`)
   - Редирект 80->443 уже в конфиге

5. **Балансировка redblue** (пункт 6)
   - Подключи `nginx-config\redblue_servers.conf` вторым include в `nginx.conf`
     (или скопируй его блоки прямо в конец `mysite.conf`)
   - `nginx.exe -s reload`
   - Обнови несколько раз `https://твой-домен/redblue` — фон должен чередоваться

6. **Демон логов** (доп. задание, необязательно)
   ```powershell
   # Ручной тестовый запуск:
   .\daemon\log_daemon.ps1

   # Как служба с автоперезапуском (нужен nssm.exe):
   .\daemon\register_service.ps1
   ```
   Логи появятся в `C:\nginx\logs\mydaemon\`.

   Если по заданию принципиально важно использовать именно `sed`/`awk`
   (а не PowerShell-аналоги) — поставь Git for Windows
   (https://git-scm.com/download/win), в нём есть Git Bash с `sed`/`awk`,
   и запусти Linux-версию демона (`daemon/log_daemon.sh` из первого архива)
   через него.

## Проверка перед сдачей
```powershell
nginx.exe -t                                  # синтаксис конфига
Invoke-WebRequest http://localhost -Method Head
curl -I https://твой-домен/
Get-Service NginxLogWatcher                   # если ставил демон как службу
```
