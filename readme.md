# HTMLLERY - HTML Gallery a not-served Immich alternative

<table> <tr> <td align="center" width="80%">
<img src="https://raw.githubusercontent.com/praxham/htmllery/refs/heads/main/desktop-screenshot.png"/></td>
<td align="center" width="20%"> <img src="https://raw.githubusercontent.com/praxham/htmllery/refs/heads/main/mobile-screenshot.png"/></tr> </table>

It is an Immich/Google Photos/iCloud Photos alternative without any Docker container or any "server" for that matter. Place the index.html and update-gallery script file in the folder of which media you wanna access from the browser (can be accessed on other devices also) and run the updater script (available for Linux, macOS and Windows), then open index.html in any browser. With the help of SMB or FTP you can access it on other devices on the same network too.

> [!WARNING]
> This is not "served" HTML, hence there's no encryption or security. If you plan to use it on a network, please use it on top of SMB or FTP or any other networking protocol with a robust password. The lack of encryption and security is a design decision. I didn't want to give people PTSD of Google Photos or iCloud or any other "cloud" for that matter, and wanted to keep the setup simple and "customizable". For me, the part of "signing in", even on a local network I know for sure is secure, is dumb. If you want security built into it, feel free to fork and add it yourself or ask an LLM to do it.

> [!IMPORTANT]
> Since it's not served, if you change the folder contents, like moving or deleting images, those will show up as broken images on the website. To update the website content, you have to run the updater script again. This is meant to be used where folder contents don't change that much, and in systems where folder contents do change often, but where you can easily stick the updater script into that update process to automate the updating. This was crucial to achieve the "no server" build: there's no actively running code, cron or server listening for changes, which are sometimes weeks or even months apart in the case of archival storage. This solution only uses "compute" when you actually want it to update.

Run these commands in the folder you wanna turn into an HTML gallery.

## Windows installation (in PowerShell)

```
$tempDir = Join-Path $env:TEMP "htmllery_$(Get-Random)"
git clone --depth 1 https://github.com/praxham/htmllery $tempDir

Copy-Item -Path (Join-Path $tempDir "index.html"), (Join-Path $tempDir "update-gallery.ps1") -Destination . -Force
Remove-Item -Path $tempDir -Recurse -Force

.\update-gallery.ps1
```

## Linux/macOS installation

```
tmp=$(mktemp -d) && \
git clone --depth 1 https://github.com/praxham/htmllery "$tmp" && \
for f in index.html update-gallery.bash; do [ -e "$f" ] || cp "$tmp/$f" .; done && \
rm -rf "$tmp" && \
bash update-gallery.bash
```

## You might also like

- [HTREAML](https://github.com/praxham/htreaml) - my not-served Jellyfin alternative, for movies and series.
- [HTMUSICL](https://github.com/praxham/htmusicl) - my not-served Navidrome alternative, for music and albums.
