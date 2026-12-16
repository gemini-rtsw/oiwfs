#!/bin/bash
# Verify an oiwfs installation on the boot server. Reads the INSTALLED startup
# script and checks every file it loads actually exists (including prm), so it
# stays correct if the load list changes.
#
# Run on the boot server host (mkotcsboot-lv1) as software; no root needed:
#   bash check-oiwfs-install.sh
# Read-only. Expected: ALL CHECKS PASSED, with the darks listed as changed
# config files (they are retaken in operation and synced from production).
D=/gemini/epics3.13.4/oiwfs/oiwfs
S=startup
IP=10.2.2.113
rc=0
note() { printf "  %-6s %s\n" "$1" "$2"; if [ "$1" = FAIL ]; then rc=1; fi; return 0; }

echo "== packages"
for p in oiwfs oiwfs-prm; do
    rpm -q $p >/dev/null 2>&1 && note OK "$(rpm -q $p)" || { note FAIL "$p not installed"; exit 1; }
done
# Config files (darks, detector parameters) are meant to change on the host;
# report them, but only a changed non-config file is a failure.
out=$(rpm -V oiwfs oiwfs-prm 2>&1)
cfg=$(echo "$out" | grep -E '^\S+\s+c ' )
bad=$(echo "$out" | grep -vE '^\S+\s+c ' | grep -v '^$')
[ -z "$bad" ] && note OK "rpm -V: every non-config file matches the package" \
    || { note FAIL "rpm -V differences:"; echo "$bad" | sed 's/^/           /'; }
[ -n "$cfg" ] && { note INFO "config files changed on this host (expected after darks/retunes):"; echo "$cfg" | sed 's/^/           /'; }

echo "== everything $S loads"
if [ -f "$D/bin/ppc604/$S" ]; then
    while read -r p; do
        f=${p/#./$D}
        [ -e "$f" ] && note OK "$p" || note FAIL "$p"
    done < <(grep -oE '(ld <|dbLoadDatabase|dbLoadRecords|pvload|iocInit \()\s*"?[./A-Za-z0-9_-]+' "$D/bin/ppc604/$S" \
             | sed -E 's/^(ld <|dbLoadDatabase|dbLoadRecords|pvload|iocInit \()\s*"?//' | grep -E '^[./]' | sort -u)
else
    note FAIL "$D/bin/ppc604/$S missing -- the crate boots this"
fi

echo "== DSP images the detector code opens"
for f in vme-39.lod timrom.lod tim-39.lod util-39.lod utilrom.lod; do
    [ -f "$D/bin/asm56000/$f" ] && note OK "bin/asm56000/$f" || note FAIL "bin/asm56000/$f"
done

echo "== the file server the crate will mount"
grep -q 'mkotcsbootv2-lv1' "$D/bin/ppc604/local" && note OK "local mounts mkotcsbootv2-lv1" \
    || note FAIL "local mounts $(grep -oE 'nfsMount "[^"]+"' "$D/bin/ppc604/local" | head -1) -- wrong build"
grep -q "cd \"$D\"" "$D/bin/ppc604/$S" && note OK "$S cd's to $D" || note FAIL "$S does not cd to $D"

echo "== dependencies"
for p in gem84-epics-runtime gem7-slalib-V1-9-4 gem7-timelib-V1-8-6 gem7-astlib-V1-4 \
         gem7-cfitsio-V4-1 hrwfs-dhs-vxlibs gem-vxworks-tornado20; do
    v=$(rpm -q "$p" 2>/dev/null) && note OK "$v" || note FAIL "$p not installed"
done

echo "== writable directories (the crate writes as NFS uid 2966)"
m=$(stat -c %a "$D/data" 2>/dev/null)
[ "$m" = 777 ] && note OK "$D/data (mode $m) -- darks" || note FAIL "$D/data mode ${m:-missing} -- darks will fail"
d=/gemdata/ioc_data/gmosoi
if [ -d "$d" ]; then m=$(stat -c %a "$d"); [ "${m: -1}" = 7 ] && note OK "$d (mode $m)" || note FAIL "$d mode $m -- uid 2966 cannot write"
else note FAIL "$d missing -- mkdir -m 777 $d"; fi

echo "== boot server: does it serve the OIWFS crate?"
b=$(rpm -q nfsv2-bootserver-tcs 2>/dev/null)
note INFO "${b:-nfsv2-bootserver-tcs not installed}"
# The RPM installs these on the HOST and the unit bind-mounts them into the
# container (/etc/exports and /home/gemvx/.rhosts), so read them here.
E=/etc/nfsv2-bootserver/tcs/exports; R=/etc/nfsv2-bootserver/tcs/rhosts
systemctl is-active -q nfsv2-bootserver-tcs && note OK "nfsv2-bootserver-tcs service running" \
    || note FAIL "nfsv2-bootserver-tcs service not running"
for e in /gemini /gemdata; do
    grep -E "^$e " "$E" 2>/dev/null | grep -q "$IP(" \
        && note OK "$e exported to $IP" || note FAIL "$e NOT exported to $IP -- install the latest boot server"
done
grep -q "^$IP " "$R" 2>/dev/null && note OK "rhosts has $IP" \
    || note FAIL "rhosts lacks $IP -- the crate's kernel load over rsh will be refused"
echo
[ $rc -eq 0 ] && echo "ALL CHECKS PASSED" || echo "SOMETHING IS MISSING -- see FAIL lines above"
exit $rc
