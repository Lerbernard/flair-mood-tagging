#!/usr/bin/env bash
# Download the MTG-Jamendo mood/theme data used by Project-FLAIR_4.
#
#   bash download_data.sh            annotations, split-0 and metadata at the exact commit (a few MB)
#   bash download_data.sh --audio    the same, plus the audio-low MP3 audio (46 GB, 100 TAR archives)
#
# The audio is only needed to recompute the MusiCNN embeddings; musicnn_embeddings_all.npz already
# holds them. Requires git and python3 (and, for --audio, pip and about 50 GB of free disk space).
set -euo pipefail

COMMIT=cafd8e20c265ed84f1e61f1c875327971f43a62f
REPO_URL=https://github.com/MTG/mtg-jamendo-dataset.git
REPO_DIR=mtg-jamendo-dataset
AUDIO_DIR=audio-low

WITH_AUDIO=0
if [ "${1:-}" = "--audio" ]; then
    WITH_AUDIO=1
fi

# 1. Clone the dataset repository once and check out the commit used in the paper.
if [ ! -d "$REPO_DIR/.git" ]; then
    git clone "$REPO_URL" "$REPO_DIR"
fi
git -C "$REPO_DIR" checkout -q "$COMMIT"
echo "MTG-Jamendo commit: $(git -C "$REPO_DIR" rev-parse HEAD)"

# 2. Check that the annotation, split and metadata files used by the notebook are present.
for f in data/autotagging_moodtheme.tsv \
         data/raw.meta.tsv \
         data/splits/split-0/autotagging_moodtheme-train.tsv \
         data/splits/split-0/autotagging_moodtheme-validation.tsv \
         data/splits/split-0/autotagging_moodtheme-test.tsv; do
    test -f "$REPO_DIR/$f" || { echo "missing: $REPO_DIR/$f" >&2; exit 1; }
    printf '  %-58s %6d rows\n' "$f" "$(( $(wc -l < "$REPO_DIR/$f") - 1 ))"
done

# 3. Optional: download, check (SHA-256) and unpack the audio-low audio with the dataset's own script.
if [ "$WITH_AUDIO" -eq 1 ]; then
    python3 -m pip install --quiet gdown requests tqdm
    mkdir -p "$AUDIO_DIR"
    python3 "$REPO_DIR/scripts/download/download.py" \
        --dataset autotagging_moodtheme --type audio-low --from mtg-fast \
        --unpack --remove "$AUDIO_DIR"
    echo "Audio unpacked into $AUDIO_DIR"
fi
