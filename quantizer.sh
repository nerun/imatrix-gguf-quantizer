#!/usr/bin/env bash
# Nerun's Imatrix GGUF Quantizer: imatrix quants, mmproj, MTP head and model card for any
# Hugging Face model, using prebuilt llama.cpp.
# Copyright (c) 2026 Daniel Dias Rodrigues (a.k.a. "Nerun")
# SPDX-License-Identifier: MIT
#
# Usage: ./quantizer.sh [options] [stage ...]
#   --config FILE        config file (default: ./quantizer.conf in the working directory)
#   --llama-build bNNNN  override LLAMA_BUILD from the config
#   --init               write a commented template config and exit
# Stages: setup download convert mmproj imatrix quant mtp card   (default: all, in this order)
#         show           print the effective configuration and exit
# Stages that the config disables (no mmproj, MTP_MODE=none) do nothing.
# Every output is written to a temp name and renamed when complete, so an interrupted
# run can simply be started again: finished files are skipped.
set -euo pipefail

WORK="$PWD"
log() { printf '\n==> %s\n' "$*"; }
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

# ---------------------------------------------------------------- template config
write_template() {
  cat > "$1" <<'CONFEOF'
# quantizer.conf -- sourced as bash by quantizer.sh (arrays use ( ... ) syntax).

# ---- model
# Hugging Face repo id or URL (https://huggingface.co/owner/name also accepted).
REPO="owner/model-name"
# Base name of every output file: $NAME-bf16.gguf, $NAME.i1-Q4_K_M.gguf, ...
NAME="model-name"

# ---- llama.cpp (prebuilt release, never upgraded automatically)
LLAMA_BUILD="b13368"              # = v1.2.0
# Oldest llama.cpp build that can load the output. Used only in the model card note;
# nothing is downloaded or run with it. Empty means the same as LLAMA_BUILD.
MIN_LLAMA_BUILD="b12977"          # = v1.1.1
LLAMA_ASSET="ubuntu-vulkan-x64"   # e.g. ubuntu-x64 for CPU only
# Where llama.cpp, the converter and the Python venv live. Point several model
# folders at the same directory to share one installation.
TOOLS_DIR="$WORK"

# ---- imatrix
IMATRIX_SRC_TYPE="q8_0"           # model used to compute the imatrix
IMATRIX_NGL=all                   # GPU layers for llama-imatrix; lower it if VRAM runs out
# Compare the imatrix entries with the model's matrix weights after computing it and
# before quantizing. yes: stop on a mismatch; warn: report only; no: skip the check.
IMATRIX_CHECK="yes"
CALIB_URL="https://gist.githubusercontent.com/bartowski1182/eb213dccb3571f863da82e99418f81e8/raw/calibration_datav3.txt"

# ---- quants (file name: $NAME.$QUANT_TAG-<type>.gguf)
QUANT_TAG="i1"
QUANTS=(
    IQ1_S IQ1_M
    IQ2_XXS IQ2_XS IQ2_S IQ2_M Q2_K_S Q2_K
    IQ3_XXS IQ3_XS IQ3_S Q3_K_S IQ3_M Q3_K_M Q3_K_L
    IQ4_XS Q4_K_S IQ4_NL Q4_0 Q4_1 Q4_K_M
    Q5_K_S Q5_K_M Q5_0 Q5_1
    Q6_K
)

# ---- vision projector; empty list = model has no vision, skip
MMPROJ_TYPES=()                   # e.g. (f16 q8_0)

# ---- MTP head
# none     : do nothing
# download : fetch ready-made MTP head GGUF file(s)
# build    : make a GGUF with only the MTP head, from REPO
# The modes are independent: there is no fallback from one to the other.
MTP_MODE="none"

# -- Only used by MTP_MODE=download
# Repo with the ready-made head, in GGUF format.
MTP_HEAD_REPO=""
# Files to fetch: names inside MTP_HEAD_REPO, or full URLs
# (https://huggingface.co/owner/repo/blob/main/file.gguf), which do not need
# MTP_HEAD_REPO.
MTP_HEAD_FILES=()

# -- Only used by MTP_MODE=build
# Where to copy the mtp.* tensors from when REPO has none. Must be a safetensors
# repo (usually the original base model, e.g. Qwen/Qwen3.5-9B), NOT a GGUF one.
MTP_BASE_REPO=""
# Output type of the generated MTP head GGUF (e.g. q8_0, bf16), which is saved
# as <NAME>-MTP-donor-<type>.gguf.
MTP_DONOR_TYPE="q8_0"

# -- Used by all MTP modes
# yes : leave the MTP block out of the main BF16, and so out of all quants
#       (recommended: with the MTP block, the imatrix computation might fail)
# no  : keep the MTP block in the main BF16 and quants, if REPO has one
#       (a head from MTP_HEAD_REPO or MTP_BASE_REPO is never added to them)
# Has no effect if REPO has no mtp.* tensors.
# This script does not graft the MTP head into the quants. Do it afterwards with
# a GGUF grafting tool, such as nerun's fork of buzz's convert.py:
# https://gist.github.com/nerun/6a3d7333815f60f1ae3c26e235136f2e
MAIN_NO_MTP="yes"

# ---- model card: the "card" stage writes gguf/README.md for the Hugging Face repo
CARD="yes"                        # yes or no
CARD_LICENSE=""                   # empty = take "license:" from the original model card
CARD_TAGS=()                      # extra front-matter tags, e.g. (qwen3.5 code vision)
CARD_INCLUDE_ORIGINAL="yes"       # append the original model card at the end
CARD_SCRIPT_URL="https://github.com/nerun/imatrix-gguf-quantizer"   # shown in the card; empty = not mentioned
CARD_TEMPLATE=""                  # custom markdown template; empty = built-in (see README)
CONFEOF
}

# ---------------------------------------------------------------- arguments
CONF="$WORK/quantizer.conf"
CLI_LLAMA_BUILD=""
STAGES=()
while [ $# -gt 0 ]; do
  case "$1" in
    --config)        [ $# -ge 2 ] || die "--config needs a file"; CONF="$2"; shift 2 ;;
    --config=*)      CONF="${1#*=}"; shift ;;
    --llama-build)   [ $# -ge 2 ] || die "--llama-build needs a value (e.g. b12977)"
                     CLI_LLAMA_BUILD="$2"; shift 2 ;;
    --llama-build=*) CLI_LLAMA_BUILD="${1#*=}"; shift ;;
    --init)          [ -e "$CONF" ] && die "$CONF already exists"
                     write_template "$CONF"; echo "Template written to $CONF"; exit 0 ;;
    -h|--help)       sed -n '2,/^set -/{/^set -/!p}' "$0"; exit 0 ;;
    -*)              die "unknown option: $1" ;;
    *)               STAGES+=("$1"); shift ;;
  esac
done

# ---------------------------------------------------------------- defaults, then config
REPO=""
NAME=""
LLAMA_BUILD="b12977"
MIN_LLAMA_BUILD=""
LLAMA_ASSET="ubuntu-vulkan-x64"
TOOLS_DIR="$WORK"
THREADS="${THREADS:-$(nproc)}"
IMATRIX_SRC_TYPE="q8_0"
IMATRIX_NGL=99
IMATRIX_CHECK="yes"
CALIB_URL="https://gist.githubusercontent.com/bartowski1182/eb213dccb3571f863da82e99418f81e8/raw/calibration_datav3.txt"
QUANT_TAG="i1"
QUANTS=(Q4_K_M)
MMPROJ_TYPES=()
MTP_MODE="none"
MTP_HEAD_REPO=""
MTP_HEAD_FILES=()
MTP_BASE_REPO=""
MTP_DONOR_TYPE="q8_0"
MAIN_NO_MTP="yes"
CARD="yes"
CARD_LICENSE=""
CARD_TAGS=()
CARD_INCLUDE_ORIGINAL="yes"
CARD_SCRIPT_URL=""
CARD_TEMPLATE=""

[ -f "$CONF" ] || die "config not found: $CONF (create one with: $0 --init)"
# shellcheck source=/dev/null
source "$CONF"
[ -n "$CLI_LLAMA_BUILD" ] && LLAMA_BUILD="$CLI_LLAMA_BUILD"

# Accept https://huggingface.co/owner/name[/tree/...] as well as owner/name.
hf_repo() {
  local r="$1"
  r="${r#https://huggingface.co/}"; r="${r#http://huggingface.co/}"
  r="${r%%/tree/*}"; r="${r%%/blob/*}"; r="${r%%/resolve/*}"; r="${r%/}"
  printf '%s' "$r"
}
is_repo() { [[ $1 =~ ^[A-Za-z0-9._-]+/[A-Za-z0-9._-]+$ ]]; }

REPO="$(hf_repo "$REPO")"
[ -n "$MTP_HEAD_REPO" ] && MTP_HEAD_REPO="$(hf_repo "$MTP_HEAD_REPO")"
[ -n "$MTP_BASE_REPO" ] && MTP_BASE_REPO="$(hf_repo "$MTP_BASE_REPO")"

# ---------------------------------------------------------------- validation
is_repo "$REPO" || die "REPO must be owner/name or a huggingface.co URL (got '$REPO')"
[ -n "$NAME" ] || die "NAME is not set in $CONF"
[[ $LLAMA_BUILD =~ ^b[0-9]+$ ]] || die "LLAMA_BUILD must look like b12977 (got '$LLAMA_BUILD')"
MIN_LLAMA_BUILD="${MIN_LLAMA_BUILD:-$LLAMA_BUILD}"
[[ $MIN_LLAMA_BUILD =~ ^b[0-9]+$ ]] || die "MIN_LLAMA_BUILD must look like b12343 (got '$MIN_LLAMA_BUILD')"
[ "${MIN_LLAMA_BUILD#b}" -le "${LLAMA_BUILD#b}" ] || die "MIN_LLAMA_BUILD ($MIN_LLAMA_BUILD) cannot be newer than LLAMA_BUILD ($LLAMA_BUILD)"
[ ${#QUANTS[@]} -gt 0 ] || die "QUANTS is empty"
[[ $IMATRIX_CHECK == yes || $IMATRIX_CHECK == warn || $IMATRIX_CHECK == no ]] \
  || die "IMATRIX_CHECK must be yes, warn or no (got '$IMATRIX_CHECK')"
case "$MTP_MODE" in
  none) ;;
  download)
    [ ${#MTP_HEAD_FILES[@]} -gt 0 ] || die "MTP_MODE=download needs MTP_HEAD_FILES"
    for e in "${MTP_HEAD_FILES[@]}"; do
      [[ $e == https://* ]] || is_repo "$MTP_HEAD_REPO" \
        || die "MTP head entry '$e' is a plain file name but MTP_HEAD_REPO is not set"
    done ;;
  build)
    [ -z "$MTP_BASE_REPO" ] || is_repo "$MTP_BASE_REPO" || die "bad MTP_BASE_REPO '$MTP_BASE_REPO'" ;;
  *) die "MTP_MODE must be none, download or build (got '$MTP_MODE')" ;;
esac

[[ $CARD == yes || $CARD == no ]] || die "CARD must be yes or no (got '$CARD')"
[ -z "$CARD_TEMPLATE" ] || [ -f "$CARD_TEMPLATE" ] || die "CARD_TEMPLATE not found: $CARD_TEMPLATE"

# ---------------------------------------------------------------- derived paths
LLAMA="$TOOLS_DIR/llama.cpp"
VENV="$TOOLS_DIR/venv"
BIN_DIR="$TOOLS_DIR/llama-bin"
TOOLS="$TOOLS_DIR/mtp_tools.py"
MODEL_DIR="$WORK/hf/$NAME"
BASE_DIR="$WORK/hf/${MTP_BASE_REPO##*/}"
MERGED_DIR="$WORK/hf/${NAME}-mtp-merged"
OUT="$WORK/gguf"
CALIB="$WORK/calibration.txt"
[ -f "$WORK/calibration_datav3.txt" ] && CALIB="$WORK/calibration_datav3.txt"  # older runs
IMATRIX="$OUT/$NAME.imatrix.gguf"
PY="$VENV/bin/python"
HF="$VENV/bin/hf"
CONVERT="$LLAMA/convert_hf_to_gguf.py"

mkdir -p "$OUT" "$WORK/hf" "$TOOLS_DIR"
BIN="$(cat "$TOOLS_DIR/.llama_bin" 2>/dev/null || true)"   # set by the setup stage

# ---------------------------------------------------------------- helpers
# build FINAL cmd... : skip if FINAL exists; otherwise run cmd with @OUT@ replaced by a
# temporary name and rename it to FINAL only on success, so Ctrl+C never leaves a
# truncated file under the final name. The temp name keeps the .gguf extension.
build() {
  local final="$1" tmp; shift
  [ -f "$final" ] && { echo "skip $(basename "$final")"; return 0; }
  tmp="$(dirname "$final")/.part-$(basename "$final")"
  rm -f "$tmp"
  CUR_TMP="$tmp"
  "${@//@OUT@/$tmp}" || return 1   # explicit: do not rely on set -e inside functions
  mv "$tmp" "$final"
  CUR_TMP=""
}

# Remove the unfinished temp file on Ctrl+C or error (an interrupted step restarts from zero anyway).
CUR_TMP=""
cleanup() { if [ -n "$CUR_TMP" ]; then rm -f "$CUR_TMP"; fi; }
trap cleanup EXIT

need_bin() {
  [ -n "$BIN" ] && [ -x "$BIN/llama-quantize" ] || die "llama.cpp binaries not found; run the setup stage first"
  # Release binaries link against libllama/libggml shipped in the same directory.
  export LD_LIBRARY_PATH="$BIN${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
}

need_py() {
  [ -x "$PY" ] && [ -f "$CONVERT" ] || die "venv or converter missing; run the setup stage first"
}

has_mtp() {  # true if the checkpoint in $1 already contains mtp.* tensors
  local r
  r="$("$PY" -I "$TOOLS" has-mtp "$1")" || die "could not inspect $1"
  [ "$r" = yes ]
}

# check_imatrix IMATRIX MODEL: compare the imatrix entries with the matrix weights of
# MODEL (same tensor names as the model the imatrix was computed on). On a mismatch with
# IMATRIX_CHECK=yes the imatrix is renamed to *.incomplete, so the next run recomputes it.
IMATRIX_OK=""
check_imatrix() {
  local imat="$1" model="$2" rc=0
  [ "$IMATRIX_CHECK" = no ] && return 0
  [ "$IMATRIX_OK" = "$imat" ] && return 0   # already checked in this run
  need_py
  [ -f "$model" ] || die "cannot check the imatrix: $model not found"
  log "Checking imatrix entries against $(basename "$model")"
  "$PY" -I "$TOOLS" imatrix-check "$LLAMA/gguf-py" "$model" "$imat" || rc=$?
  if [ $rc -eq 0 ]; then
    IMATRIX_OK="$imat"
    return 0
  fi
  if [ $rc -ne 1 ]; then
    [ "$IMATRIX_CHECK" = warn ] && { echo "WARNING: imatrix check could not run; continuing"; return 0; }
    die "imatrix check could not run (set IMATRIX_CHECK=warn to skip it)"
  fi
  if [ "$IMATRIX_CHECK" = warn ]; then
    echo "WARNING: the imatrix does not cover every matrix weight; continuing (IMATRIX_CHECK=warn)"
    return 0
  fi
  mv -f "$imat" "$imat.incomplete"
  die "incomplete imatrix, renamed to $(basename "$imat").incomplete
The usual cause is llama-imatrix running part of the model outside the GPU: IMATRIX_NGL
lower than the layer count, or auto. A run with every layer on one device (all on the
GPU, or -ngl 0 --no-op-offload on the CPU) collects every entry.
If the list above looks wrong for this architecture, rename the file back and set
IMATRIX_CHECK=warn."
}

accepts_no_mtp() {  # true if the converter accepts --no-mtp for the architecture in $1
  local r
  r="$("$PY" -I "$TOOLS" accepts-no-mtp "$LLAMA" "$1")" || die "could not query the converter about $1"
  [ "$r" = yes ]
}

# ---------------------------------------------------------------- stages
stage_show() {
  cat <<EOF
config        $CONF
REPO          $REPO
NAME          $NAME
llama.cpp     $LLAMA_BUILD ($LLAMA_ASSET) in $TOOLS_DIR
min build     $MIN_LLAMA_BUILD (model card note only)
imatrix       from $IMATRIX_SRC_TYPE, ngl=$IMATRIX_NGL, check=$IMATRIX_CHECK
quants        $NAME.$QUANT_TAG-{${QUANTS[*]}}.gguf
mmproj        ${MMPROJ_TYPES[*]:-(none)}
MTP           $MTP_MODE${MTP_HEAD_REPO:+ from $MTP_HEAD_REPO}${MTP_BASE_REPO:+ (base: $MTP_BASE_REPO)}
model card    $CARD${CARD_TEMPLATE:+ (template: $CARD_TEMPLATE)}
output        $OUT
EOF
  [ "$MTP_MODE" = download ] && printf 'MTP files     %s\n' "${MTP_HEAD_FILES[@]}"
  return 0
}

stage_setup() {
  local tag="$LLAMA_BUILD" old
  old="$(cat "$TOOLS_DIR/.llama_tag" 2>/dev/null || true)"

  # Reuse an existing download as-is; never fetch a different build on its own.
  if [ -n "$BIN" ] && [ -x "$BIN/llama-quantize" ] && [ -f "$CONVERT" ] && [ -x "$PY" ]; then
    if [ -n "$old" ] && [ "$old" != "$tag" ]; then
      die "llama.cpp $old is installed in $TOOLS_DIR but $tag was requested; set LLAMA_BUILD=$old or delete $BIN_DIR $LLAMA $TOOLS_DIR/.llama_tag"
    fi
    log "Using existing llama.cpp ${old:-(unknown build)} in $BIN"
    need_bin
    return
  fi
  if [ -n "$old" ] && [ "$old" != "$tag" ]; then
    die "partial setup of llama.cpp $old found; set LLAMA_BUILD=$old or delete $BIN_DIR $LLAMA $TOOLS_DIR/.llama_tag"
  fi

  local url="https://github.com/ggml-org/llama.cpp/releases/download/$tag/llama-$tag-bin-$LLAMA_ASSET.tar.gz"
  log "Downloading llama.cpp $tag"
  echo "$url"
  mkdir -p "$BIN_DIR"
  if [ -z "$(find "$BIN_DIR" -name llama-quantize 2>/dev/null)" ]; then
    curl -fL "$url" -o "$TOOLS_DIR/llama-release.tar.gz"
    tar -xzf "$TOOLS_DIR/llama-release.tar.gz" -C "$BIN_DIR"
    rm -f "$TOOLS_DIR/llama-release.tar.gz"
  fi
  echo "$tag" > "$TOOLS_DIR/.llama_tag"
  BIN="$(dirname "$(find "$BIN_DIR" -name llama-quantize | head -n1)")"
  chmod +x "$BIN"/llama-* 2>/dev/null || true
  echo "$BIN" > "$TOOLS_DIR/.llama_bin"
  need_bin
  "$BIN/llama-quantize" --help >/dev/null 2>&1 || [ $? -le 1 ] || die "llama-quantize does not run (missing libs?)"

  # The converter script is not in the binary release: take it from the same tag.
  log "Fetching convert_hf_to_gguf.py and Python deps from tag $tag"
  [ -d "$LLAMA" ] || git clone --depth 1 --branch "$tag" https://github.com/ggml-org/llama.cpp "$LLAMA"
  log "Creating Python venv"
  [ -d "$VENV" ] || python3 -m venv "$VENV"
  "$PY" -m pip install -U pip
  (cd "$LLAMA" && "$PY" -m pip install -r requirements/requirements-convert_hf_to_gguf.txt \
        "huggingface_hub[cli]" safetensors)
}

stage_download() {
  need_py
  log "Downloading $REPO"
  "$HF" download "$REPO" --local-dir "$MODEL_DIR"
}

fetch_base_mtp() {  # only used by stage_mtp when the checkpoint lacks mtp.* tensors
  log "No MTP tensors in $REPO; fetching MTP shard(s) from $MTP_BASE_REPO"
  # --include does not fail if the index is absent (single-file checkpoint).
  "$HF" download "$MTP_BASE_REPO" --include config.json model.safetensors.index.json --local-dir "$BASE_DIR"
  local shards s
  shards="$("$PY" -I "$TOOLS" shards "$BASE_DIR")" || die "could not read $MTP_BASE_REPO index"
  [ -n "$shards" ] || die "$MTP_BASE_REPO lists no mtp.* tensors"
  for s in $shards; do
    "$HF" download "$MTP_BASE_REPO" "$s" --local-dir "$BASE_DIR"
  done
}

stage_convert() {
  need_py; need_bin
  log "Converting text model to BF16 GGUF"
  local extra=() help
  help="$("$PY" "$CONVERT" --help)"
  if [[ $help == *--no-mtp* ]]; then
    if has_mtp "$MODEL_DIR"; then
      if [ "$MAIN_NO_MTP" = yes ]; then extra+=(--no-mtp); fi
    # Without mtp.* tensors the flag is still needed: the Qwen3.5 converter assumes an MTP
    # block and aborts. Some architectures reject the flag, so ask the converter first.
    elif accepts_no_mtp "$MODEL_DIR"; then
      extra+=(--no-mtp)
    fi
  fi
  build "$OUT/$NAME-bf16.gguf" "$PY" "$CONVERT" "$MODEL_DIR" \
      --outtype bf16 --outfile @OUT@ "${extra[@]}"
  log "Creating $IMATRIX_SRC_TYPE copy for imatrix computation"
  build "$OUT/$NAME-$IMATRIX_SRC_TYPE.gguf" "$BIN/llama-quantize" \
      "$OUT/$NAME-bf16.gguf" @OUT@ "${IMATRIX_SRC_TYPE^^}" "$THREADS"
}

stage_mmproj() {
  [ ${#MMPROJ_TYPES[@]} -gt 0 ] || { log "mmproj disabled in config; skipping"; return 0; }
  need_py
  log "Converting mmproj (${MMPROJ_TYPES[*]})"
  local t
  for t in "${MMPROJ_TYPES[@]}"; do
    build "$OUT/mmproj-$NAME-$t.gguf" "$PY" "$CONVERT" "$MODEL_DIR" \
        --mmproj --outtype "$t" --outfile @OUT@
  done
}

stage_imatrix() {
  need_bin
  log "Computing imatrix"
  [ -f "$CALIB" ] || { curl -fL "$CALIB_URL" -o "$CALIB.part" && mv "$CALIB.part" "$CALIB"; }
  build "$IMATRIX" "$BIN/llama-imatrix" \
      -m "$OUT/$NAME-$IMATRIX_SRC_TYPE.gguf" -f "$CALIB" \
      -o @OUT@ -ngl "$IMATRIX_NGL" -t "$THREADS"
  check_imatrix "$IMATRIX" "$OUT/$NAME-$IMATRIX_SRC_TYPE.gguf"
}

stage_quant() {
  need_bin
  [ -f "$IMATRIX" ] || die "imatrix not found; run the imatrix stage first"
  check_imatrix "$IMATRIX" "$OUT/$NAME-bf16.gguf"
  log "Quantizing with imatrix"
  local q
  for q in "${QUANTS[@]}"; do
    build "$OUT/$NAME.$QUANT_TAG-$q.gguf" "$BIN/llama-quantize" --imatrix "$IMATRIX" \
        "$OUT/$NAME-bf16.gguf" @OUT@ "$q" "$THREADS"
  done
}

stage_mtp() {
  case "$MTP_MODE" in
    none)     log "MTP disabled in config; skipping" ;;
    download) mtp_download ;;
    build)    mtp_build ;;
  esac
}

mtp_download() {
  need_py
  log "Downloading MTP head"
  local e repo rev file n
  for e in "${MTP_HEAD_FILES[@]}"; do
    if [[ $e == https://* ]]; then
      [[ ${e#https://huggingface.co/} =~ ^([^/]+/[^/]+)/(blob|resolve)/([^/]+)/(.+)$ ]] \
        || die "not a Hugging Face file URL: $e"
      repo="${BASH_REMATCH[1]}"; rev="${BASH_REMATCH[3]}"; file="${BASH_REMATCH[4]%%\?*}"
    else
      repo="$MTP_HEAD_REPO"; rev="main"; file="$e"
    fi
    "$HF" download "$repo" "$file" --revision "$rev" --local-dir "$OUT/mtp-head"
    n="$("$PY" -I "$TOOLS" count-gguf "$LLAMA/gguf-py" "$OUT/mtp-head/$file")" || die "could not read $file"
    [ "$n" -gt 0 ] || die "$file has no MTP/nextn tensors"
    echo "OK: $n MTP/nextn tensors in $file"
  done
}

mtp_build() {
  need_py
  log "Building MTP head GGUF ($MTP_DONOR_TYPE)"
  local src="$MODEL_DIR" donor="$OUT/$NAME-MTP-donor-$MTP_DONOR_TYPE.gguf" n
  if has_mtp "$MODEL_DIR"; then
    echo "Checkpoint contains mtp.* tensors; using them."
  else
    [ -n "$MTP_BASE_REPO" ] || die "$REPO has no mtp.* tensors and MTP_BASE_REPO is not set"
    fetch_base_mtp
    "$PY" -I "$TOOLS" merge "$MODEL_DIR" "$BASE_DIR" "$MERGED_DIR"
    src="$MERGED_DIR"
  fi
  # --mtp exports only the MTP head (plus embeddings and output); older converters lack it.
  local extra=() help
  help="$("$PY" "$CONVERT" --help)"
  [[ $help =~ (^|[^-a-z])--mtp([^-a-z]|$) ]] && extra+=(--mtp)
  build "$donor" "$PY" "$CONVERT" "$src" --outtype "$MTP_DONOR_TYPE" --outfile @OUT@ "${extra[@]}"
  # An older converter silently drops mtp.*; check the result instead of trusting it.
  n="$("$PY" -I "$TOOLS" count-gguf "$LLAMA/gguf-py" "$donor")" || die "could not read $donor"
  [ "$n" -gt 0 ] || die "donor has no MTP/nextn tensors; converter in $LLAMA lacks MTP support"
  echo "Donor OK: $n MTP/nextn tensors in $donor"
}

stage_card() {
  [ "$CARD" = yes ] || { log "model card disabled in config; skipping"; return 0; }
  [ -x "$PY" ] || die "venv missing; run the setup stage first"
  log "Generating model card"
  local args=() q t f
  args+=(--out "$OUT/README.md" --name "$NAME" --repo "$REPO" --llama-build "$LLAMA_BUILD" --min-llama-build "$MIN_LLAMA_BUILD")
  args+=(--imatrix-type "$IMATRIX_SRC_TYPE" --calib-url "$CALIB_URL" --quant-tag "$QUANT_TAG")
  args+=(--main-has-mtp "$([ "$MAIN_NO_MTP" = yes ] && echo no || echo yes)")
  if [ -n "$CARD_TEMPLATE" ]; then args+=(--template "$CARD_TEMPLATE"); fi
  if [ -n "$CARD_LICENSE" ]; then args+=(--license "$CARD_LICENSE"); fi
  if [ -n "$CARD_SCRIPT_URL" ]; then args+=(--script-url "$CARD_SCRIPT_URL"); fi
  if [ "$CARD_INCLUDE_ORIGINAL" = yes ] && [ -f "$MODEL_DIR/README.md" ]; then
    args+=(--original "$MODEL_DIR/README.md")
  fi
  for t in "${CARD_TAGS[@]}"; do args+=(--tag "$t"); done
  # The card lists the .gguf files actually present in $OUT (renamed or hand-made ones too)
  args+=(--dir "$OUT")
  # Inherited license: ship the original LICENSE file(s) next to the quants (never overwrite)
  if [ -z "$CARD_LICENSE" ]; then
    for f in "$MODEL_DIR"/[Ll][Ii][Cc][Ee][Nn][CcSs][Ee]*; do
      [ -f "$f" ] || continue
      if [ -e "$OUT/${f##*/}" ]; then
        echo "keep existing ${f##*/}"
      else
        cp -- "$f" "$OUT/" && echo "copied ${f##*/} from the original repository"
      fi
    done
  fi
  "$PY" -I "$TOOLS" card "${args[@]}"
}

# ---------------------------------------------------------------- helper script
cat > "$TOOLS" <<'PYEOF'
"""Helpers to find and graft an MTP head (mtp.* tensors) into a checkpoint."""
import json
import sys
from pathlib import Path


def is_mtp(name):
    return name.startswith("mtp.") or ".mtp." in name


def distill_keys(d):
    from safetensors import safe_open
    keys = []
    for p in sorted(Path(d).glob("*.safetensors")):
        with safe_open(str(p), "pt") as f:
            keys += [(k, p.name) for k in f.keys()]
    return keys


def base_map(base):
    from safetensors import safe_open
    idx = Path(base) / "model.safetensors.index.json"
    if idx.exists():
        wm = json.loads(idx.read_text())["weight_map"]
        return {k: v for k, v in wm.items() if is_mtp(k)}
    with safe_open(str(Path(base) / "model.safetensors"), "pt") as f:
        return {k: "model.safetensors" for k in f.keys() if is_mtp(k)}


CARD_MARKER = "<!-- generated by quantizer.sh; remove this line to keep manual edits -->"

DEFAULT_CARD = """{{FRONT_MATTER}}

{{MARKER}}

# {{NAME}} GGUF

Weighted/imatrix GGUF quantizations of [{{REPO}}](https://huggingface.co/{{REPO}}), made with llama.cpp {{LLAMA_BUILD}}.

## Files

{{FILE_TABLE}}
{{MMPROJ_SECTION}}{{MTP_SECTION}}{{USAGE}}{{HOW_MADE}}{{LICENSE_SECTION}}{{ORIGINAL_CARD}}
"""


def fmt_size(n):
    if n >= 1024 ** 3:
        return f"{n / 1024 ** 3:.1f} GiB (~{n / 1000 ** 3:.1f} GB)"
    return f"{n / 1024 ** 2:.0f} MiB (~{n / 1000 ** 2:.0f} MB)"


def split_front_matter(text):
    """Split a Hugging Face README into (front matter, body)."""
    if text.startswith("---\n"):
        end = text.find("\n---", 4)
        if end != -1:
            nl = text.find("\n", end + 4)
            body = text[nl + 1:] if nl != -1 else ""
            return text[4:end], body.lstrip("\n")
    return "", text


def card(argv):
    """Generate the model card (README.md) for the published GGUF repository."""
    import argparse
    import os
    import re
    from urllib.parse import quote

    ap = argparse.ArgumentParser(prog="card")
    for opt in ("out", "name", "repo"):
        ap.add_argument(f"--{opt}", required=True)
    for opt in ("llama-build", "min-llama-build", "calib-url", "template", "license", "script-url",
                "original", "quant-tag"):
        ap.add_argument(f"--{opt}", default="")
    ap.add_argument("--imatrix-type", default="q8_0")
    ap.add_argument("--main-has-mtp", default="no")
    ap.add_argument("--dir", required=True)
    ap.add_argument("--tag", action="append", default=[])
    a = ap.parse_args(argv)

    def calib_link(url):
        """Markdown link for the calibration text; a raw gist URL points to the gist page."""
        m = re.match(r"https://gist\.githubusercontent\.com/([^/]+)/([0-9a-f]+)/raw/(?:[0-9a-f]+/)?([^/?#]+)", url)
        if m:
            user, gid, fname = m.groups()
            return f"[{user}'s {fname.rsplit('.', 1)[0]}](https://gist.github.com/{user}/{gid})"
        fname = url.split("?")[0].rstrip("/").rsplit("/", 1)[-1] or url
        return f"[{fname}]({url})"

    def label_of(stem):
        """File name minus model name, separators and extension: 'i1-Q4_K_M', 'BF16'."""
        stem = re.sub(r"\.gguf$", "", stem, flags=re.I)
        if stem.lower().startswith(a.name.lower()):
            stem = stem[len(a.name):]
        return stem.lstrip(".-_") or stem

    # Sort every .gguf in the output folder (and mtp-head/) into the card sections.
    # Hidden files (.part-* temporaries) are ignored.
    llm, extra, mmproj, mtp = [], [], [], []
    tag = f"{a.quant_tag}-".lower() if a.quant_tag else ""
    for d in (a.dir, os.path.join(a.dir, "mtp-head")):
        if not os.path.isdir(d):
            continue
        for fname in sorted(os.listdir(d)):
            path = os.path.join(d, fname)
            low = fname.lower()
            if not low.endswith(".gguf") or fname.startswith(".") or not os.path.isfile(path):
                continue
            size = os.path.getsize(path)
            if d != a.dir or "-mtp-donor-" in low:
                mtp.append((fname, "", size))
            elif low.startswith("mmproj-"):
                mmproj.append((fname, label_of(fname[len("mmproj-"):]), size))
            elif low.endswith(".imatrix.gguf"):
                extra.append((fname, "imatrix", size))
            else:
                lb = label_of(fname)
                # Unquantized files need no note; other files without the quant tag had no imatrix
                if tag and tag not in lb.lower() and not re.search(r"(^|[-_.])(b?f16|f32)$", lb, re.I):
                    lb += " (no imatrix)"
                llm.append((fname, lb, size))

    def table(rs, label_head=None):
        if not rs:
            return ""
        if label_head:
            lines = [f"| File | {label_head} | Size |", "| ---- | ---- | ---- |"]
            lines += [f"| {f} | {lb} | {fmt_size(s)} |" for f, lb, s in rs]
        else:
            lines = ["| File | Size |", "| ---- | ---- |"]
            lines += [f"| {f} | {fmt_size(s)} |" for f, _, s in rs]
        return "\n".join(lines) + "\n"

    by_size = lambda r: (r[2], r[0])
    llm.sort(key=by_size)
    mmproj.sort(key=by_size)

    # Original model card: reused for the license and appended at the end
    orig_fm, orig_body = "", ""
    if a.original and os.path.isfile(a.original):
        with open(a.original, encoding="utf-8", errors="replace") as f:
            orig_fm, orig_body = split_front_matter(f.read())
    lic = a.license
    if not lic:
        m = re.search(r"^license:\s*(.+?)\s*$", orig_fm, re.M)
        if m:
            lic = m.group(1).strip("'\"")

    # License file shipped with the quants (copied by the card stage): link to it, relative
    # to the repository root, where the Hugging Face card lives
    lic_file = ""
    if os.path.isdir(a.dir):
        lic_file = next((f for f in sorted(os.listdir(a.dir))
                         if re.match(r"licen[cs]e", f, re.I) and os.path.isfile(os.path.join(a.dir, f))), "")
    lic_text = f"[{lic}]({quote(lic_file)})" if lic_file else lic

    tags = []
    for t in ["gguf", "imatrix", "llama.cpp"] + a.tag:
        if t not in tags:
            tags.append(t)
    fm = ["---", "library_name: gguf"]
    if lic:
        fm.append(f"license: {lic}")
    fm += ["base_model:", f"- {a.repo}", "base_model_relation: quantized", "tags:"]
    fm += [f"- {t}" for t in tags] + ["---"]

    cmd = f"llama-server -m {a.name}.{a.quant_tag}-<QUANT>.gguf"
    if mmproj:
        cmd += f" \\\n    --mmproj {mmproj[0][0]}"
    steps = [
        f"Converted to BF16 with `convert_hf_to_gguf.py` (llama.cpp {a.llama_build}).",
        f"Computed the importance matrix with `llama-imatrix` on a {a.imatrix_type.upper()} copy of the model"
        + (f", using {calib_link(a.calib_url)}." if a.calib_url else "."),
        "Made every quant from the BF16 file with `llama-quantize --imatrix`.",
    ]
    how = "\n## How it was made\n\n" + "\n".join(f"{i}. {s}" for i, s in enumerate(steps, 1)) + "\n"
    if a.script_url:
        how += f"\nScript: [Nerun's Imatrix GGUF Quantizer]({a.script_url})\n"

    subs = {
        "MARKER": CARD_MARKER,
        "FRONT_MATTER": "\n".join(fm),
        "NAME": a.name,
        "REPO": a.repo,
        "LLAMA_BUILD": a.llama_build,
        "MIN_LLAMA_BUILD": a.min_llama_build or a.llama_build,
        "FILE_TABLE": table(llm + extra, "Quant") or "_No files found yet._\n",
        "MMPROJ_SECTION": (
            "\n## Vision projector (mmproj)\n\n"
            "Load one of these with `--mmproj`, next to any quant above.\n\n"
            + table(mmproj, "Type")) if mmproj else "",
        "MTP_SECTION": (
            "\n## MTP head\n\n" + table(mtp)
            + ("" if a.main_has_mtp == "yes" else
               "\nThe quants listed under Files do not contain the MTP block; "
               "these files hold the MTP head separately.\n")) if mtp else "",
        "USAGE": ("\n## Usage\n\n```sh\n# Replace <QUANT> with the quant of the file you downloaded\n"
                  + cmd + "\n```\n"
                  + f"\nThese files need llama.cpp {a.min_llama_build or a.llama_build} or newer: "
                  "older builds may fail to load them (for example with a missing tensor error).\n"),
        "HOW_MADE": how,
        "LICENSE_SECTION": (
            f"\n## License\n\nThese files are derived from [{a.repo}](https://huggingface.co/{a.repo}) "
            f"and keep its license: {lic_text}.\n") if lic else "",
    }
    orig_card = ("\n## Original model card\n\nThe model card of the original repository is "
                 "reproduced below for reference.\n\n---\n\n" + orig_body.rstrip() + "\n"
                 ) if orig_body.strip() else ""

    if a.template:
        with open(a.template, encoding="utf-8") as f:
            tpl = f.read()
    else:
        tpl = DEFAULT_CARD
    has_marker = "{{MARKER}}" in tpl
    out = re.sub(r"\{\{(\w+)\}\}", lambda m: subs.get(m.group(1), m.group(0)), tpl)
    out = re.sub(r"\n{3,}", "\n\n", out)
    out = out.replace("{{ORIGINAL_CARD}}", orig_card)  # last, so its text is never touched
    out = out.rstrip() + "\n"
    if not has_marker:
        out += "\n" + CARD_MARKER + "\n"

    # Never overwrite a card that was edited by hand (marker removed)
    target = a.out
    if os.path.exists(target):
        with open(target, encoding="utf-8", errors="replace") as f:
            if CARD_MARKER not in f.read():
                root, ext = os.path.splitext(target)
                target = root + ".generated" + ext
                print(f"note: {a.out} has no generator marker (manual edits?); writing {target} instead")
    tmp = os.path.join(os.path.dirname(target) or ".", ".part-" + os.path.basename(target))
    with open(tmp, "w", encoding="utf-8") as f:
        f.write(out)
    os.replace(tmp, target)
    if not llm:
        print(f"note: no model .gguf files found in {a.dir}", file=sys.stderr)
    print(f"wrote {target}")


def layer_ranges(nums):
    """[0, 1, 2, 5, 7, 8] -> '0-2, 5, 7-8'"""
    out, start, prev = [], None, None
    for n in sorted(nums):
        if start is not None and n == prev + 1:
            prev = n
            continue
        if start is not None:
            out.append(f"{start}-{prev}" if start != prev else f"{start}")
        start = prev = n
    if start is not None:
        out.append(f"{start}-{prev}" if start != prev else f"{start}")
    return ", ".join(out)


def by_kind(names):
    """Group blk.N.<kind> names by kind, with the layer numbers of each."""
    kinds = {}
    for n in names:
        parts = n.split(".", 2)
        if len(parts) == 3 and parts[1].isdigit():
            kinds.setdefault(parts[2], []).append(int(parts[1]))
        else:
            kinds.setdefault(n, [])
    return "\n".join(f"    {k:<36} layers {layer_ranges(v)}" if v else f"    {k}"
                     for k, v in sorted(kinds.items()))


def imatrix_check(argv):
    """Compare the entries of an imatrix GGUF with the matrix weights of the model.

    llama-imatrix collects one entry per blk.* weight used in a matrix product. The
    expected set is every blk.*.weight with at least two dimensions, minus norms and
    convolutions (2D but not matrix products) and minus layers holding the MTP/nextn
    block, which the imatrix run never executes. Exit 0: complete; 1: mismatch; 2: error.
    """
    if len(argv) != 3:
        sys.exit("usage: imatrix-check GGUF_PY_DIR MODEL.gguf IMATRIX.gguf")
    sys.path.insert(0, argv[0])  # use the gguf-py from the same llama.cpp tag
    import gguf
    try:
        model = gguf.GGUFReader(argv[1])
        imat = gguf.GGUFReader(argv[2])
    except Exception as e:  # legacy .dat imatrix, truncated file, ...
        print(f"imatrix check: cannot read the files: {e}", file=sys.stderr)
        sys.exit(2)

    tensors = {t.name: t for t in model.tensors}
    mtp_layers = {n.split(".")[1] for n in tensors
                  if n.startswith("blk.") and ("nextn" in n or ".mtp" in n)}
    expected = set()
    for n, t in tensors.items():
        if not (n.startswith("blk.") and n.endswith(".weight")):
            continue
        if n.split(".")[1] in mtp_layers:
            continue
        if sum(1 for d in t.shape if int(d) > 1) < 2:  # vectors: norms, scales, biases
            continue
        last = n[:-len(".weight")].rsplit(".", 1)[-1]
        if "norm" in last or "conv" in last:
            continue
        expected.add(n)
    if not expected:
        print("imatrix check: found no matrix weights in the model", file=sys.stderr)
        sys.exit(2)

    got = {t.name[:-len(".in_sum2")] for t in imat.tensors if t.name.endswith(".in_sum2")}
    missing = expected - got
    unknown = got - set(tensors)
    unexpected = (got & set(tensors)) - expected
    layers = len({n.split(".")[1] for n in expected})
    print(f"imatrix check: {len(got & expected)} of {len(expected)} expected entries "
          f"({layers} layers)" + (f", MTP layer(s) {', '.join(sorted(mtp_layers))} excluded"
                                  if mtp_layers else ""))
    if unexpected:
        print(f"  note: {len(unexpected)} collected entries were not expected "
              "(the expected set may be off for this architecture):")
        print(by_kind(unexpected))
    if missing:
        print(f"  MISSING {len(missing)} entries:")
        print(by_kind(missing))
    if unknown:
        print(f"  {len(unknown)} entries are not tensors of this model "
              "(imatrix computed on another model?):")
        print(by_kind(unknown))
    sys.exit(1 if missing or unknown else 0)


def main():
    cmd = sys.argv[1]
    if cmd == "has-mtp":
        print("yes" if any(is_mtp(k) for k, _ in distill_keys(sys.argv[2])) else "no")
    elif cmd == "accepts-no-mtp":
        llama, model = sys.argv[2:4]
        sys.path[:0] = [llama, str(Path(llama) / "gguf-py")]
        try:
            from conversion import get_model_class
            hp = json.loads((Path(model) / "config.json").read_text())
            arch = (hp.get("text_config") or {}).get("architectures") or hp.get("architectures")
            ok = getattr(get_model_class(arch[0]), "supports_mtp_export", False)
        except (ImportError, NotImplementedError, TypeError, IndexError):
            ok = False  # old converter or unknown architecture: do not pass the flag
        print("yes" if ok else "no")
    elif cmd == "shards":
        idx = Path(sys.argv[2]) / "model.safetensors.index.json"
        if not idx.exists():  # single-file checkpoint: the whole file is needed
            print("model.safetensors")
            return
        wm = json.loads(idx.read_text())["weight_map"]
        print("\n".join(sorted({v for k, v in wm.items() if is_mtp(k)})))
    elif cmd == "merge":
        from safetensors import safe_open
        from safetensors.torch import save_file
        distill, base, out = map(Path, sys.argv[2:5])
        out.mkdir(parents=True, exist_ok=True)
        mmap = base_map(base)
        if not mmap:
            sys.exit("no mtp.* tensors found in base checkpoint")
        tensors = {}
        for shard in sorted(set(mmap.values())):
            with safe_open(str(base / shard), "pt") as f:
                for k in f.keys():
                    if is_mtp(k):
                        tensors[k] = f.get_tensor(k)
        save_file(tensors, str(out / "model-mtp.safetensors"), metadata={"format": "pt"})
        weight_map = dict(distill_keys(distill))
        weight_map.update({k: "model-mtp.safetensors" for k in tensors})
        (out / "model.safetensors.index.json").write_text(
            json.dumps({"metadata": {}, "weight_map": weight_map}, indent=2))
        for p in distill.iterdir():  # link everything else (weights, tokenizer, configs)
            if p.name != "model.safetensors.index.json" and not (out / p.name).exists():
                (out / p.name).symlink_to(p.resolve())
        print(f"merged {len(tensors)} mtp tensors into {out}")
    elif cmd == "count-gguf":
        sys.path.insert(0, sys.argv[2])  # use the gguf-py from the same llama.cpp tag
        import gguf
        r = gguf.GGUFReader(sys.argv[3])
        print(sum(1 for t in r.tensors if "nextn" in t.name or "mtp" in t.name))
    elif cmd == "card":
        card(sys.argv[2:])
    elif cmd == "imatrix-check":
        imatrix_check(sys.argv[2:])
    else:
        sys.exit(f"unknown command {cmd}")


main()
PYEOF

# ---------------------------------------------------------------- dispatch
[ ${#STAGES[@]} -eq 0 ] && STAGES=(setup download convert mmproj imatrix quant mtp card)
for s in "${STAGES[@]}"; do
  declare -F "stage_$s" >/dev/null || die "unknown stage: $s"
done
stage_show
for s in "${STAGES[@]}"; do
  [ "$s" = show ] && continue
  "stage_$s"
done
[[ " ${STAGES[*]} " == *" show "* && ${#STAGES[@]} -eq 1 ]] || log "Done. Output in $OUT"
