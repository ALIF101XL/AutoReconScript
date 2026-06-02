#!/bin/bash
# Author : @ALIF101XL
# License : MIT Indonesia
# Focus : eLearning IT

# INSTALL SIX TOOLS :
# go install -v github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest
# sleep 1
# go install -v github.com/projectdiscovery/httpx/cmd/httpx@latest
# sleep 1
# go install -v github.com/projectdiscovery/dnsx/cmd/dnsx@latest
# sleep 1
# go install -v github.com/projectdiscovery/naabu/v2/cmd/naabu@latest
# sleep 1
# go install github.com/projectdiscovery/katana/cmd/katana@latest
# sleep 1
# go install github.com/hahwul/dalfox/v2@latest

clear

# =========================================================
# CONFIG
# =========================================================

RESULT_DIR = "outfolder"
mkdir -p "$RESULT_DIR"

timestamp = $(date +"%Y%m%d_%H%M%S")

echo "================================================="
echo "          AUTOMATED RECON WORKFLOW"
echo "================================================="
echo ""

# =========================================================
# INPUT TARGET
# =========================================================

echo "1. Single Target"
echo "2. Target List"
echo ""

read -p "[?] Choose : " mode

echo ""

# =========================================================
# SINGLE TARGET
# =========================================================

if ["$mode" = "1"]; then

read -p "[?] Input target : " target

targets = ("$target")

# =========================================================
# TARGET LIST
# =========================================================

elif ["$mode" = "2"]; then

read -p "[?] Input target file : " file

if [! -f "$file"]; then
echo "[!] File not found!"
exit 1
fi

mapfile -t targets < "$file"

else

  echo "[!] Invalid option"
exit 1

fi

# =========================================================
# LOOP TARGET
# =========================================================

for target in "$ {
  targets[@]}"; do

echo ""
echo "================================================="
echo "[+] TARGET : $target"
echo "================================================="
echo ""

domain = $(echo "$target" | sed 's|https://||' | sed 's|http://||' | cut -d':' -f1)

target_dir = "$RESULT_DIR/$domain"
mkdir -p "$target_dir"

# =====================================================
# SUBFINDER
# =====================================================

echo "[+] Running subfinder..."

subfinder \
-d "$domain" \
-t 10 \
-o "$target_dir/subfinder.txt"

# =====================================================
# AMASS
# =====================================================

echo "[+] Running amass..."

amass enum \
-d "$domain" >> "$target_dir/amass.txt"

# =====================================================
# MERGE
# =====================================================

echo "[+] Merging results..."

cat \
"$target_dir/subfinder.txt" \
"$target_dir/amass.txt" \
2>/dev/null | sort -u \ > "$target_dir/allsub.txt"

# =====================================================
# DNSX
# =====================================================

echo "[+] Running dnsx..."

dnsx \
-l "$target_dir/subfinder.txt" \
-a -o "$target_dir/dnsx.txt"

# =====================================================
# HTTPX
# =====================================================

echo "[+] Running httpx..."

httpx \
-l "$target_dir/subfinder.txt" \
-dashboard -sc -fr -o "$target_dir/httpx.txt"

# =====================================================
# NAABU
# =====================================================

echo "[+] Running naabu..."

naabu \
-host "$domain" \
-dashboard -top-ports 30 \
-rate 200 \
-o "$target_dir/naabu.txt"

# =====================================================
# KATANA
# =====================================================

echo "[+] Running katana..."

katana \
-u "https://$target" \
-silent -d 10 -o "$target_dir/katana.txt"

# =====================================================
# PARAMETER EXTRACTION
# =====================================================

echo "[+] Extracting parameters..."

grep '=' "$target_dir/katana.txt" \ > "$target_dir/params.txt"

# =====================================================
# DALFOX
# =====================================================

echo "[+] Running dalfox..."

if [-s "$target_dir/params.txt"]; then

dalfox file \
"$target_dir/params.txt" \
--skip-mining-all \
-o "$target_dir/dalfox.txt"

else

  dalfox url \
"https://$target/index.php?id=" \
-o "$target_dir/dalfox.txt"

fi

# =====================================================
# FINISHED
# =====================================================

echo ""
echo "[✓] Finished : $target"
echo "[+] Saved    : $target_dir"
echo ""

done

# =========================================================
# DONE
# =========================================================

echo "================================================="
echo "[✓] ALL TASK COMPLETED"
echo "================================================="
echo ""