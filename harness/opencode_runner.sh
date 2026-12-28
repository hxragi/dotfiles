#!/usr/bin/env bash
set -euo pipefail

STATE_DIR="${STATE_DIR:-state}"
MODELS_FILE="$STATE_DIR/MODELS.txt"
IDX_FILE="$STATE_DIR/.model_idx"
PRIMARY_MODEL="${PRIMARY_MODEL:-opencode/iceman-free}"

# 1. Прочекать и закэшировать бесплатные модели
refresh_models() {
  echo "[opencode] fetching available models..." >&2
  local raw
  raw="$(opencode models 2>/dev/null || true)"

  if [[ -z "$raw" ]]; then
    echo "[opencode] ERROR: 'opencode models' returned empty output" >&2
    exit 1
  fi

  # Фильтр фришных моделей (:free, -free, /free), PRIMARY_MODEL всегда первой
  local free_models
  free_models="$(printf '%s\n' "$raw" | grep -iE '(:free|-free|/free)' | sort -u || true)"

  : > "$MODELS_FILE"
  if printf '%s\n' "$raw" | grep -Fxq "$PRIMARY_MODEL"; then
    echo "$PRIMARY_MODEL" >> "$MODELS_FILE"
    printf '%s\n' "$free_models" | grep -Fxv "$PRIMARY_MODEL" >> "$MODELS_FILE" || true
  elif [[ -n "$free_models" ]]; then
    printf '%s\n' "$free_models" >> "$MODELS_FILE"
  fi
  sed -i '/^$/d' "$MODELS_FILE"
  echo 0 > "$IDX_FILE"

  if [[ ! -s "$MODELS_FILE" ]]; then
    echo "[opencode] No ':free' / '-free' models matched automatically." >&2
    echo "[opencode] Available models dumped to $STATE_DIR/MODELS_ALL.txt — copy the ones you want into $MODELS_FILE" >&2
    printf '%s\n' "$raw" > "$STATE_DIR/MODELS_ALL.txt"
    exit 1
  fi

  echo "[opencode] Found $(wc -l < "$MODELS_FILE") free models -> $MODELS_FILE" >&2
  cat "$MODELS_FILE" >&2
}

# 2. Запустить промпт с ротацией моделей при ошибке / 429
run_with_rotation() {
  local prompt="$1"
  [[ -s "$MODELS_FILE" ]] || refresh_models

  mapfile -t models < "$MODELS_FILE"
  local total="${#models[@]}"
  (( total > 0 )) || { echo "[opencode] MODELS.txt is empty" >&2; exit 1; }

  local start_idx=0
  [[ -f "$IDX_FILE" ]] && start_idx="$(cat "$IDX_FILE")"
  (( start_idx >= 0 && start_idx < total )) || start_idx=0

  local attempt model tmp_log
  tmp_log="/tmp/opencode_last.log"

  for ((attempt = 0; attempt < total; attempt++)); do
    local idx=$(( (start_idx + attempt) % total ))
    model="${models[$idx]}"

    echo "[opencode] try model ($((attempt + 1))/$total): $model" >&2

    if opencode run --auto --archived -m "$model" "$prompt" 2>&1 | tee "$tmp_log"; then
      if ! grep -qiE '(status[^0-9]*429|error:.*(429|rate.?limit|quota|too many requests|usage limit|limit exceeded|limit reached|overloaded|capacity))' "$tmp_log"; then
        # Остаёмся на текущей рабочей модели до следующего лимита/ошибки
        echo "$idx" > "$IDX_FILE"
        return 0
      fi
      echo "[opencode] RATE LIMIT detected on $model — rotating to next..." >&2
    else
      echo "[opencode] FAILED on $model — rotating to next..." >&2
    fi

    sleep 2
  done

  echo "[opencode] All $total free models failed on this prompt." >&2
  return 1
}

case "${1:-}" in
  --refresh)
    refresh_models
    ;;
  --run)
    shift
    run_with_rotation "$1"
    ;;
  *)
    echo "Usage: $0 --refresh | --run \"<prompt>\"" >&2
    exit 1
    ;;
esac
