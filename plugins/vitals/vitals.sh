#!/usr/bin/env bash
# One sample of the machine's vitals for the Vitals bar widget, one per line:
#   cpu  <busy %>
#   mem  <used bytes> <total bytes>
#   disk <used bytes> <total bytes>            the root filesystem, as df counts it
#   gpu  <busy %> <VRAM used MiB> <VRAM total MiB> <°C>
#   gpu  asleep                                a powered-down NVIDIA GPU, left asleep
# No gpu line without nvidia-smi.

# CPU load over a fifth of a second: busy is everything but idle and iowait.
read -r _ u n s i w q sq st _ </proc/stat
sleep 0.2
read -r _ u2 n2 s2 i2 w2 q2 sq2 st2 _ </proc/stat
total=$(( (u2 + n2 + s2 + i2 + w2 + q2 + sq2 + st2) - (u + n + s + i + w + q + sq + st) ))
idle=$(( (i2 + w2) - (i + w) ))
echo "cpu $(( total > 0 ? 100 * (total - idle) / total : 0 ))"

awk '/^MemTotal:/ { t = $2 } /^MemAvailable:/ { a = $2 } END { if (t) print "mem", (t - a) * 1024, t * 1024 }' /proc/meminfo

# used + avail, not size: the same share df prints, without the root reserve.
df -B1 --output=used,avail / 2>/dev/null | awk 'NR == 2 { print "disk", $1, $1 + $2 }'

if command -v nvidia-smi >/dev/null 2>&1; then
  # Asking a runtime-suspended GPU would wake it and drain a laptop battery.
  if grep -qs suspended /sys/bus/pci/drivers/nvidia/*/power/runtime_status; then
    echo "gpu asleep"
  else
    nvidia-smi --query-gpu=utilization.gpu,memory.used,memory.total,temperature.gpu \
      --format=csv,noheader,nounits 2>/dev/null \
      | awk -F', *' 'NR == 1 && NF == 4 { print "gpu", $1, $2, $3, $4 }'
  fi
fi
