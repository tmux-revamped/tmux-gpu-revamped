#!/bin/sh

gpu_revamped_dir=$(cd "$(dirname "$0")" && pwd)
"${gpu_revamped_dir}/bin/gpu-revamped" apply
