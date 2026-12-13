#!/bin/bash
# Run on the Linux build host. All system changes stay in a disposable overlay.
set -euo pipefail
if (( EUID != 0 ));then echo "Use sudo with a Jessie root, certutil root and DEB" >&2;exit 1;fi
if [[ ${1:-} != --isolated ]];then
    dir=$(mktemp -d /var/tmp/navigator-test.XXXXXXXX)
    trap 'rmdir "$dir"' EXIT
    unshare -mpnf --mount-proc --propagation private "$0" --isolated "$dir" "$@"
    exit

fi
[[ $$ == 1 ]] || exit 1
dir=$2
shift 2
lower=$(realpath "$1")
nssroot=$(realpath "$2")
deb=$(realpath "$3")
fixture=$(realpath "$(dirname "$0")/fixture.py")
ip link set lo up
mount -t tmpfs -o size=1G tmpfs "$dir"
cd "$dir"
mkdir upper work root
mount -t overlay overlay -o "lowerdir=$lower,upperdir=$dir/upper,workdir=$dir/work" root
mount -t proc proc root/proc
mount -t tmpfs tmpfs root/tmp
mount -t tmpfs tmpfs root/dev/shm
mount --bind root/tmp "$nssroot/tmp"
cleanup() {
    set +e
    for pid in ${browser:-} ${server:-} ${xvfb:-}; do kill "$pid" 2>/dev/null;done
    wait
}
trap cleanup EXIT
cp "$deb" root/tmp/test.deb
cp /usr/bin/qemu-x86_64 root/tmp/
chroot root dpkg-query -W kousaka-navigator || true
chroot root dpkg -i /tmp/test.deb
chroot root apt-get check
mount -t tmpfs tmpfs /tmp
export DISPLAY=:91
Xvfb "$DISPLAY" -screen 0 1280x800x24 -nolisten tcp -ac >xvfb.log 2>&1 & xvfb=$!
sleep 1
mkdir -p root/tmp/.X11-unix
mount --bind /tmp/.X11-unix root/tmp/.X11-unix
sed -i '/localhost/d' root/etc/hosts
echo '127.0.0.1 localhost' >>root/etc/hosts
for key in ca valid untrusted;do
    openssl req -x509 -newkey rsa:2048 -nodes -days 2 -keyout "$key.key" -out "$key.crt" \
        -subj "/CN=localhost" -addext 'subjectAltName=DNS:localhost' 2>/dev/null
done
openssl x509 -x509toreq -in valid.crt -signkey valid.key -out leaf.csr 2>/dev/null
printf 'subjectAltName=DNS:localhost\nbasicConstraints=CA:FALSE\nextendedKeyUsage=serverAuth\n' >ext
openssl x509 -req -in leaf.csr -CA ca.crt -CAkey ca.key -CAcreateserial -days 2 -extfile ext -out valid.crt
cp ca.crt root/tmp/
python3 "$fixture" >server.log 2>&1 & server=$!
for i in {1..30};do test -f ready && break;sleep .1;done
test -f ready
for mode in native firefox sse2;do
    start=$(wc -l <server.log)
    profile=/tmp/profile-$mode
    mkdir "root$profile"
    for db in sql dbm;do
        chroot "$nssroot" certutil -N -d "$db:$profile" --empty-password
        chroot "$nssroot" certutil -A -d "$db:$profile" -n Fixture -t 'C,,' -i /tmp/ca.crt
    done
    if [[ $mode == firefox ]];then
        cat >"root$profile/user.js" <<'PREF'
user_pref("general.useragent.compatMode", 2);
user_pref("general.useragent.compatMode.gecko", true);
user_pref("general.useragent.compatMode.firefox", true);
PREF
    fi
    chown -R 1000:1000 "root$profile"
    run=(/usr/bin/kousaka-navigator)
    if [[ $mode == sse2 ]];then
        run=(/tmp/qemu-x86_64 -cpu qemu64,-pni,-ssse3,-sse4.1,-sse4.2,-sse4a,-popcnt,-avx,-avx2,-aes,-fma,-bmi1,-bmi2
             -E LD_LIBRARY_PATH=/usr/lib/kousaka-navigator /usr/lib/kousaka-navigator/kousakanavigator)
    fi
    chroot --userspec=1000:1000 root /usr/bin/env -i HOME="$profile" DISPLAY="$DISPLAY" PATH=/usr/bin:/bin \
       LANG=C LIBGL_ALWAYS_SOFTWARE=1 "${run[@]}" -no-remote -profile "$profile" https://localhost:18443/ >"$mode.log" 2>&1 &
    browser=$!
    passed=no
    for i in {1..160};do
        kill -0 "$browser" 2>/dev/null || break
        if xdotool search --onlyvisible --name 'KIRINO-PASS' >/dev/null; then passed=yes;break;fi
        sleep .5
    done
    xdotool search --onlyvisible --name . getwindowname %@ 2>/dev/null | head -10 || true
    tail -n "+$((start+1))" server.log >"$mode.events"
    cat "$mode.events"
    tail -10 "$mode.log"
    test "$passed" = yes
    ! grep -E '/wronghost|/untrusted' server.log || exit 1
    grep -q 'TLS-REJECT 18443 SSLV3_ALERT_BAD_CERTIFICATE' "$mode.events"
    grep -q 'TLS-REJECT 18444 TLSV1_ALERT_UNKNOWN_CA' "$mode.events"
    grep -Eq '^18443 / .*KousakaNavigator/35[.]1[.]0' "$mode.events"
    if [[ $mode == firefox ]];then
        grep -Eq '^18443 / .*Firefox/[0-9]' "$mode.events"
    elif grep -Eq '^18443 / .*Firefox/' "$mode.events";then
        exit 1
    fi
    kill "$browser"; wait "$browser" || true;browser=
    echo "PASS $mode"
    sleep 1
done
chroot root dpkg --purge kousaka-navigator
chroot root apt-get check
chroot root dpkg -i /tmp/test.deb
chroot root apt-get check
