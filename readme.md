<img src="data:image/svg+xml,%3Csvg width='100' height='100' viewBox='0 0 100 100' fill='none' xmlns='http://www.w3.org/2000/svg'%3E%3Cpath d='M94.9978 31.1454V58.5496L87.663 52.2498C84.1531 49.2348 78.4833 49.2348 74.9734 52.2498L56.2539 68.3143C52.744 71.3292 47.0742 71.3292 43.5643 68.3143L42.0344 67.0543C38.8395 64.2644 33.7546 63.9944 30.1547 66.4243L8.01541 81.2739L7.52043 81.6339C5.85548 78.034 5.0005 73.7591 5.0005 68.8542V31.1454C5.0005 14.7659 14.7652 5.0012 31.1447 5.0012H68.8536C85.2331 5.0012 94.9978 14.7659 94.9978 31.1454Z' fill='url(%23paint0_linear_1869_34)'/%3E%3Cpath d='M36.4957 42.7105C42.4106 42.7105 47.2052 37.9157 47.2052 32.0009C47.2052 26.0861 42.4106 21.2912 36.4957 21.2912C30.5809 21.2912 25.786 26.0861 25.786 32.0009C25.786 37.9157 30.5809 42.7105 36.4957 42.7105Z' fill='%23FFA600'/%3E%3Cpath d='M95 58.55V68.8547C95 85.2342 85.2353 94.9989 68.8558 94.9989H31.1472C19.6725 94.9989 11.3928 90.1841 7.52289 81.6343L8.01787 81.2743L30.1572 66.4248C33.7571 63.9949 38.8419 64.2648 42.0366 67.0548L43.5666 68.3147C47.0765 71.3296 52.7463 71.3296 56.2562 68.3147L74.9756 52.2502C78.4855 49.2353 84.1553 49.2353 87.6652 52.2502L95 58.55Z' fill='url(%23paint1_linear_1869_34)'/%3E%3Cdefs%3E%3ClinearGradient id='paint0_linear_1869_34' x1='49.9991' y1='5.0012' x2='49.9991' y2='81.6339' gradientUnits='userSpaceOnUse'%3E%3Cstop stop-color='%233C76EE'/%3E%3Cstop offset='1' stop-color='%2399C1F2'/%3E%3C/linearGradient%3E%3ClinearGradient id='paint1_linear_1869_34' x1='51.2614' y1='49.989' x2='51.2614' y2='94.9989' gradientUnits='userSpaceOnUse'%3E%3Cstop stop-color='%2352751A'/%3E%3Cstop offset='1' stop-color='%2399DB31'/%3E%3C/linearGradient%3E%3C/defs%3E%3C/svg%3E" width="100" height="100" alt="icon" />

# HTMLLERY - a non-served Immich alternative

It is an Immich/Google Photos/iCloud Photos alternative without any Docker container or any "server" for that matter. Place the gallery.html and update-gallery script file in the folder of which media you wanna access from the browser (can be accessed on other devices also) and run the updater script (available for Linux, macOS and Windows), then open gallery.html in any browser. With the help of SMB or FTP you can access it on other devices on the same network too.

> [!WARNING]
> This is not "served" HTML, hence there's no encryption or security. If you plan to use it on a network, please use it on top of SMB or FTP or any other networking protocol with a robust password. The lack of encryption and security is a design decision. I didn't want to give people PTSD of Google Photos or iCloud or any other "cloud" for that matter, and wanted to keep the setup simple and "customizable". For me, the part of "signing in", even on a local network I know for sure is secure, is dumb. If you want security built into it, feel free to fork and add it yourself or ask an LLM to do it.

> [!IMPORTANT]
> Since it's not served, if you change the folder contents, like moving or deleting images, those will show up as broken images on the website. To update the website content, you have to run the updater script again. This is meant to be used where folder contents don't change that much, and in systems where folder contents do change often, but where you can easily stick the updater script into that update process to automate the updating. This was crucial to achieve the "no server" build: there's no actively running code, cron or server listening for changes, which are sometimes weeks or even months apart in the case of archival storage. This solution only uses "compute" when you actually want it to update.

Run these commands in the folder you wanna turn into an HTML gallery.

## Windows installation (in PowerShell)

```
$tempDir = Join-Path $env:TEMP "htmllery_$(Get-Random)"
git clone https://github.com/praxham/htmllery $tempDir

Remove-Item (Join-Path $tempDir "README.md"), (Join-Path $tempDir "update-gallery.bash"), (Join-Path $tempDir ".git") -Recurse -Force -ErrorAction SilentlyContinue
Copy-Item -Path "$tempDir\*" -Destination . -Recurse -Force
Remove-Item -Path $tempDir -Recurse -Force

.\update-gallery.ps1
```

## Linux/macOS installation

```
rm -rf /tmp/repo && \
git clone https://github.com/praxham/htmllery /tmp/repo && \
rm -rf /tmp/repo/readme.md /tmp/repo/update-gallery.ps1 /tmp/repo/.git && \
cp -r --update=none /tmp/repo/. . && \
rm -rf /tmp/repo && \
bash update-gallery.bash
```
