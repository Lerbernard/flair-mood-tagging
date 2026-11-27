Project-FLAIR_4: dataset package
================================

This package holds everything needed to reproduce the results in the paper and in
Project-FLAIR_4_notebook.ipynb without downloading the 46 GB of audio.


1. Source
---------
  Dataset   MTG-Jamendo, mood/theme subset (Bogdanov et al., 2019, "The MTG-Jamendo Dataset
            for Automatic Music Tagging", ICML 2019 Workshop on Machine Learning for Music Discovery).
  Website   https://github.com/MTG/mtg-jamendo-dataset
  Version   GitHub commit cafd8e20c265ed84f1e61f1c875327971f43a62f (short: cafd8e2)
  Accessed  2026-10-25 (annotations and metadata); audio downloaded and embedded in November 2026
  Split     Official split-0 (data/splits/split-0 in the dataset repository)


2. Size
-------
  Full mood/theme annotation file   18,486 tracks, 59 tags
  Official split-0                  17,982 tracks, 56 tags
                                      train       9,949 tracks
                                      validation  3,802 tracks
                                      test        4,231 tracks
  The three tags ambiental, horror and mellow are in the full file but not in split-0,
  so they are not used.
  Track metadata (raw.meta.tsv)     56,639 rows (all MTG-Jamendo tracks)
  Audio (not included)              audio-low version: mono MP3, 46 GB in 100 TAR archives
                                    (the full-quality version is 152 GB)


3. Contents of this package
---------------------------
  README.txt                              this file
  download_data.sh                        downloads the dataset at the exact commit (and, optionally,
                                          the audio); see section 8
  mtg-jamendo/autotagging_moodtheme.tsv   full mood/theme annotation file (18,486 tracks, 59 tags)
  mtg-jamendo/splits/split-0/autotagging_moodtheme-train.tsv
  mtg-jamendo/splits/split-0/autotagging_moodtheme-validation.tsv
  mtg-jamendo/splits/split-0/autotagging_moodtheme-test.tsv
                                          official split-0 partitions
  mtg-jamendo/raw.meta.tsv                track metadata: TRACK_ID, ARTIST_ID, ALBUM_ID, TRACK_NAME,
                                          ARTIST_NAME, ALBUM_NAME, RELEASEDATE, URL
  mtg-jamendo/autotagging_moodtheme_audio-low_sha256_tars.txt
                                          SHA-256 checksums of the 100 audio-low TAR archives
  embeddings/musicnn_embeddings_all.npz   MusiCNN audio embeddings for all 17,982 split-0 tracks

  The files under mtg-jamendo/ are unchanged copies of the files at commit cafd8e2.
  No audio files are included.

  musicnn_embeddings_all.npz contains two arrays:
    ids   (17982,)      track IDs, for example "track_0000948"
    emb   (17982, 200)  float32, one 200-dimensional MusiCNN embedding per track


4. Input features
-----------------
  Text   One string per track: title + " " + artist name + " " + album name, from raw.meta.tsv,
         joined to the tracks by TRACK_ID. Turned into TF-IDF features (unigrams and bigrams, at
         most 10,000 features, minimum document frequency 2), fitted on the training tracks only.
  Audio  Pre-trained Essentia MusiCNN model msd-musicnn-1 (frozen, trained on the Million Song
         Dataset). Each audio-low MP3 is loaded as mono at 16 kHz and cut into 3-second patches;
         the 200-dimensional output of the layer model/dense/BiasAdd is averaged over all patches
         of the full track. These averages are the vectors stored in musicnn_embeddings_all.npz.
         The notebook standardises them (training statistics only) before classification.


5. Target
---------
  56 binary labels per track, one for each official split-0 mood/theme tag (multi-label: a track
  can have several tags). Every split-0 track has at least one tag. Training examples per tag
  range from 59 (sexy) to 927 (happy). The 14 tags with the fewest training examples (59 to 159)
  form the "uncommon" group: sexy, fast, groovy, travel, heavy, holiday, powerful, funny, party,
  hopeful, nature, retro, children, trailer.


6. Preprocessing
----------------
  - The annotation files are tab-separated, with a variable number of tags per row; everything
    after the fifth column is read as the tag list.
  - raw.meta.tsv is parsed line by line on tab characters, not with a CSV reader, because some
    album names start with a double quote. Two rows contain an extra empty tab inside the text
    fields; the empty piece is dropped. After joining, no split-0 track has a missing title,
    artist or album.
  - The official split-0 partitions are used unchanged. No track, artist or album appears in
    more than one partition (checked in the notebook).
  - Audio: each TAR archive was checked against its SHA-256 checksum, the split-0 tracks in it
    were embedded, and the audio was deleted before the next archive was downloaded.
  - No other filtering, cleaning or augmentation.


7. Reproducing the results without the audio
---------------------------------------------
  1. Put Project-FLAIR_4_notebook.ipynb in any folder (or clone
     https://github.com/Lerbernard/flair-mood-tagging). If the file
     FLAIR_Group_4_results/musicnn_embeddings_all.npz is not next to it, the notebook downloads it
     from the repository; to work offline, create FLAIR_Group_4_results/ and copy
     embeddings/musicnn_embeddings_all.npz from this package into it.
  2. Install the packages listed in the notebook's first cell.
  3. Keep RUN_AUDIO = False in the notebook's setup cell (RUN_FINAL_TEST = True prints the
     test results) and run all cells. The notebook clones the dataset repository and checks out
     commit cafd8e2 itself, so the files under mtg-jamendo/ are provided for inspection and
     offline use. If there is no internet access, run download_data.sh beforehand on a
     connected machine and copy its mtg-jamendo-dataset folder next to the notebook.
  Tested with Python 3.12.3 on Ubuntu 24.04 (WSL2): scikit-learn 1.6.1, numpy 2.5.4,
  pandas 3.1.1, scipy 1.18.1, joblib 1.6.0. A full run takes about 2 minutes on a laptop.


8. Downloading the dataset
--------------------------
  bash download_data.sh               clone MTG-Jamendo at commit cafd8e2 (annotations, splits,
                                      metadata; a few MB)
  bash download_data.sh --audio       also download and unpack the 46 GB audio-low MP3 audio
                                      (only needed to recompute the embeddings, which takes many
                                      hours; set RUN_AUDIO = True in the notebook for that)


9. License
----------
  MTG-Jamendo metadata and annotations: Creative Commons BY-NC-SA 4.0
  (https://creativecommons.org/licenses/by-nc-sa/4.0/), Copyright 2019-2023 Music Technology
  Group, Universitat Pompeu Fabra. The copies in this package are redistributed unchanged under
  that license. The audio is under individual Creative Commons licenses (audio_licenses.txt in
  the dataset repository) and is not redistributed here. The dataset is for non-commercial
  research and academic use only.
  The MusiCNN embeddings were computed by the authors from that audio with the Essentia model
  msd-musicnn-1 and are shared under the same non-commercial terms.
